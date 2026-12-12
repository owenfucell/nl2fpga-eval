#!/usr/bin/env python3
"""
Hardware Benchmark — Verilog Prompt Converter

Converts Verilog prompts from benchmark_dataset.csv into equivalent
prompts for VHDL, PyMTL3, Chisel3, Bambu HLS C, and Bluespec (BSV)
by calling the OpenRouter API.

Usage examples:
    # Convert all prompts using default model
    python convert_prompts.py \
        --input-csv ./benchmark_dataset.csv \
        --output-csv ./converted_prompts.csv \
        --model openai/gpt-4o-mini

    # Only convert specific languages
    python convert_prompts.py \
        --input-csv ./benchmark_dataset.csv \
        --output-csv ./converted_prompts.csv \
        --languages vhdl chisel pymtl3

    # Build benchmark dataset first, then convert
    python convert_prompts.py \
        --build-dataset \
        --rtllm-path ./RTLLM \
        --output-csv ./converted_prompts.csv \
        --model openai/gpt-4o-mini

    # Resume from partial output (skips already-converted rows)
    python convert_prompts.py \
        --input-csv ./benchmark_dataset.csv \
        --output-csv ./converted_prompts.csv \
        --resume
"""

import os
import sys
import re
import json
import time
import argparse
import configparser
import warnings

import pandas as pd
from tqdm import tqdm

warnings.filterwarnings("ignore", category=UserWarning)

# ═══════════════════════════════════════════════════════════════
#  Meta-prompt templates for each target language
# ═══════════════════════════════════════════════════════════════

META_PROMPTS = {
    "vhdl": (
        "Convert the following Verilog design specification into an equivalent VHDL design request. "
        "Replace \"verilog designer\" with \"VHDL designer\", replace all references to \"module\" with "
        "\"entity/architecture\", and replace port syntax descriptions with VHDL-style port descriptions "
        "(std_logic / std_logic_vector). Keep the functional specification unchanged.\n\n"
        "Original prompt:\n{prompt}"
    ),
    "pymtl3": (
        "Convert the following Verilog design specification into an equivalent PyMTL3 design request. "
        "Replace \"verilog designer\" with \"PyMTL3 hardware designer\", rewrite port descriptions using "
        "PyMTL3 types (InPort, OutPort, mk_bits), and ask for a Python class inheriting from Component. "
        "Keep the functional specification unchanged.\n\n"
        "Original prompt:\n{prompt}"
    ),
    "chisel": (
        "Convert the following Verilog design specification into an equivalent Chisel3 design request. "
        "Replace \"verilog designer\" with \"Chisel3 hardware designer\", rewrite port descriptions using "
        "Chisel types (Input, Output, UInt, Bool), and ask for a Scala class extending Module. "
        "Keep the functional specification unchanged.\n\n"
        "Original prompt:\n{prompt}"
    ),
    "bambu_c": (
        "Convert the following Verilog design specification into an equivalent HLS C design request "
        "targeting Bambu HLS (PandA framework). Replace \"verilog designer\" with \"HLS C designer using Bambu\".\n\n"
        "The generated C code must follow ALL of these rules:\n\n"
        "## Allowed\n"
        "- Standard C99/C11 only\n"
        "- Headers: <stdint.h>, <stdbool.h>, <string.h> (memcpy/memset only)\n"
        "- Integer types: int, unsigned int, short, unsigned short, char, unsigned char, "
        "uint8_t, uint16_t, uint32_t, uint64_t, int8_t, int16_t, int32_t, int64_t, bool, _Bool\n"
        "- Bitwise operators: &, |, ^, ~, <<, >>\n"
        "- Static local variables for sequential state (registers): static uint8_t reg = 0;\n"
        "- Pointers for output ports: void top_module(uint8_t in, uint8_t *out)\n"
        "- Fixed-bound for loops (Bambu will unroll or pipeline them)\n"
        "- Ternary operator, if/else, switch/case\n"
        "- Structs (plain C structs, no methods)\n"
        "- Arrays with compile-time-known sizes\n\n"
        "## FORBIDDEN — will cause compilation failure\n"
        "- #include <ap_int.h>, <ap_fixed.h>, <ap_uint.h>, <ac_int.h>, <ac_fixed.h> — "
        "these are Xilinx/Mentor proprietary, NOT available in Bambu\n"
        "- ap_int<N>, ap_uint<N>, ac_int<N>, ac_fixed<N> types — use stdint.h types instead\n"
        "- #include <iostream>, <cstdio>, <cstdlib>, <vector>, <algorithm> — no C++ STL\n"
        "- C++ features: classes, templates, namespaces, operator overloading, references (&)\n"
        "- Dynamic memory: malloc, free, new, delete\n"
        "- System calls: printf, scanf, exit, assert\n"
        "- Floating point (float, double) — unless the design explicitly requires it\n"
        "- Recursion (not synthesizable)\n"
        "- Function pointers\n"
        "- Variable-length arrays (VLA)\n\n"
        "## Interface Convention\n"
        "- The top-level function MUST be named `top_module` (Bambu uses --top-fname=top_module)\n"
        "- Return type should be void; use pointers for outputs\n"
        "- Inputs are value parameters; outputs are pointer parameters\n"
        "- For multi-bit ports wider than 64 bits, use arrays: void top_module(uint8_t in[16], uint8_t out[16])\n\n"
        "## Bit-width Mapping (Verilog → Bambu C)\n"
        "- input [7:0] a   → uint8_t a\n"
        "- output [7:0] q  → uint8_t *q\n"
        "- input clk       → (implicit in Bambu, omit from function signature)\n"
        "- reg [7:0] state → static uint8_t state\n"
        "- input [31:0] x  → uint32_t x\n"
        "- input [N-1:0]   → uint8_t x[N/8] (array for ports wider than 64 bits)\n\n"
        "Rewrite the port descriptions using the above C types and conventions. "
        "Keep the functional specification unchanged.\n\n"
        "Original prompt:\n{prompt}"
    ),
    "bluespec": (
        "Convert the following Verilog design specification into an equivalent Bluespec SystemVerilog "
        "design request. Replace \"verilog designer\" with \"Bluespec designer\", rewrite port descriptions "
        "using BSV types (Bit#(N), Bool), and ask for a BSV module following the \"module mkTop\" naming "
        "convention. Keep the functional specification unchanged.\n\n"
        "Original prompt:\n{prompt}"
    ),
}

ALL_LANGUAGES = list(META_PROMPTS.keys())


# ═══════════════════════════════════════════════════════════════
#  API helpers
# ═══════════════════════════════════════════════════════════════

def load_api_key() -> str:
    cfg_path = os.path.join(os.getcwd(), "keys2.cfg")
    if os.path.exists(cfg_path):
        config = configparser.ConfigParser()
        config.read(cfg_path)
        key = config.get("openrouter", "api_key", fallback=None)
        if key:
            return key
    return os.environ.get("OPENROUTER_API_KEY", "")


def call_model(client, model, prompt, reasoning_effort=None, retries=3, delay=5) -> str:
    """Call the model and return the response text, or '' on failure."""
    for attempt in range(retries):
        try:
            kwargs = dict(
                model=model,
                messages=[{"role": "user", "content": prompt}],
            )
            if reasoning_effort:
                kwargs["extra_body"] = {"reasoning": {"effort": reasoning_effort}}

            response = client.chat.completions.create(**kwargs)
            return response.choices[0].message.content or ""
        except Exception as e:
            print(f"  [Attempt {attempt + 1}/{retries}] Error: {e}")
            if attempt < retries - 1:
                time.sleep(delay)
    return ""


# Reasoning-effort fallback chain (least reasoning → most)
EFFORT_CHAIN = ["none", "minimal", "low", "medium", "high"]


def probe_min_reasoning(client, model, retries=2, delay=3):
    """Probe the model to find the lowest supported reasoning effort.

    Tries the chain:  None → minimal → low → medium → high
    Returns the first effort level that produces a successful response.
    If all fail, returns None (caller should abort or fall back).
    """
    probe_prompt = "Reply with only the word: OK"

    for effort in EFFORT_CHAIN:
        label = effort or "None (no reasoning param)"
        print(f"  Probing reasoning_effort={label} ...", end=" ", flush=True)
        try:
            kwargs = dict(
                model=model,
                messages=[{"role": "user", "content": probe_prompt}],
                max_tokens=64,
            )
            if effort is not None:
                kwargs["extra_body"] = {"reasoning": {"effort": effort}}

            response = client.chat.completions.create(**kwargs)
            text = response.choices[0].message.content or ""
            if text.strip():
                print(f"✅  (got: {text.strip()[:40]!r})")
                return effort
            else:
                print("⚠️  empty response, trying next")
        except Exception as e:
            err_str = str(e)
            print(f"❌  {err_str[:120]}")
            # Transient errors → retry same level once
            for r in range(retries - 1):
                time.sleep(delay)
                try:
                    response = client.chat.completions.create(**kwargs)
                    text = response.choices[0].message.content or ""
                    if text.strip():
                        print(f"    └─ retry {r+1} ✅  (got: {text.strip()[:40]!r})")
                        return effort
                except Exception:
                    pass

    print("  ⚠️  All effort levels failed during probe!")
    return None


# ═══════════════════════════════════════════════════════════════
#  Dataset builder (reused from inference.py)
# ═══════════════════════════════════════════════════════════════

def build_benchmark_dataset(rtllm_path="./RTLLM") -> pd.DataFrame:
    """Build the benchmark dataset from VerilogEval + RTLLM sources."""
    # Import here so the script works even without these deps
    # when only --input-csv is used.
    from datasets import load_dataset

    master_batch = []

    def estimate_locm(code):
        if not code:
            return 0
        return (len(re.findall(r'\balways\b', code)) * 3
                + len(re.findall(r'\bcase\b', code)) * 2
                + len(re.findall(r'\bassign\b', code)))

    def assemble_ve_code(prompt, body):
        clean_body = body.strip()
        if clean_body.endswith("endmodule"):
            clean_body = clean_body[:-9].strip()
        return f"{prompt.strip()}\n\n// Golden Implementation\n{clean_body}\n\nendmodule"

    # VerilogEval
    print("Processing VerilogEval ...")
    ve_ds = load_dataset("dakies/nvlabs-verilogeval", split="test")
    for item in ve_ds:
        assembled_gold = assemble_ve_code(item["prompt"], item["canonical_solution"])
        llm_input = f"{item['detail_description']}\n\n{item['prompt']}"
        master_batch.append({
            "task_id": f"VE_{item['task_id']}",
            "source": "VerilogEval",
            "prompt": llm_input,
            "gold_code": assembled_gold,
            "testbench": item["test"],
            "locm_score": estimate_locm(item["canonical_solution"]),
            "category": "Basic",
        })

    # RTLLM
    print(f"Processing RTLLM from: {rtllm_path} ...")
    for root, _, files in os.walk(rtllm_path):
        if "design_description.txt" not in files:
            continue
        folder_name = os.path.basename(root)
        spec_p = os.path.join(root, "design_description.txt")
        design_p = os.path.join(root, f"verified_{folder_name}.v")
        tb_p = os.path.join(root, "testbench.v")

        if not os.path.exists(design_p):
            continue
        try:
            spec = open(spec_p, encoding="utf-8", errors="ignore").read()
            gold = open(design_p, encoding="utf-8", errors="ignore").read()
            gold = re.sub(r"\bmodule\s+\w+", f"module {folder_name}", gold, count=1)
            tb_code = open(tb_p, encoding="utf-8", errors="ignore").read() if os.path.exists(tb_p) else ""
            master_batch.append({
                "task_id": f"RTL_{folder_name}",
                "source": "RTLLM",
                "prompt": spec,
                "gold_code": gold,
                "testbench": tb_code,
                "locm_score": estimate_locm(gold),
                "category": "High (Project)",
            })
        except Exception as e:
            print(f"  Error reading {folder_name}: {e}")

    df = pd.DataFrame(master_batch).drop_duplicates(subset=["gold_code"]).reset_index(drop=True)
    print(f"✅ Dataset built: {len(df)} unique tasks")
    return df


# ═══════════════════════════════════════════════════════════════
#  Core conversion logic
# ═══════════════════════════════════════════════════════════════

def convert_prompts(df: pd.DataFrame, client, model: str,
                    languages: list, retries: int, delay: int,
                    output_csv: str, resume: bool,
                    reasoning_effort=None) -> pd.DataFrame:
    """
    For each row in df, call the API to convert the Verilog prompt
    into each target language. Returns a DataFrame with one row per
    (task_id, language) pair.
    """

    # Load existing results for resume mode
    existing = {}
    if resume and os.path.exists(output_csv):
        df_existing = pd.read_csv(output_csv)
        for _, row in df_existing.iterrows():
            existing[(row["task_id"], row["language"])] = row["converted_prompt"]
        print(f"  Resuming — {len(existing)} already-converted entries loaded.")

    rows = []
    total = len(df) * len(languages)

    with tqdm(total=total, desc="Converting prompts") as pbar:
        for _, task_row in df.iterrows():
            task_id = task_row["task_id"]
            source = task_row["source"]
            original_prompt = task_row["prompt"]

            for lang in languages:
                pbar.set_postfix(task=task_id, lang=lang)

                # Skip if already done (resume mode)
                if (task_id, lang) in existing:
                    rows.append({
                        "task_id": task_id,
                        "source": source,
                        "language": lang,
                        "original_prompt": original_prompt,
                        "converted_prompt": existing[(task_id, lang)],
                    })
                    pbar.update(1)
                    continue

                meta = META_PROMPTS[lang].format(prompt=original_prompt)
                converted = call_model(client, model, meta,
                                       reasoning_effort=reasoning_effort,
                                       retries=retries, delay=delay)

                rows.append({
                    "task_id": task_id,
                    "source": source,
                    "language": lang,
                    "original_prompt": original_prompt,
                    "converted_prompt": converted,
                })

                # Incremental save after each language conversion
                _save_csv(pd.DataFrame(rows), output_csv)
                pbar.update(1)

    return pd.DataFrame(rows)


def _save_csv(df: pd.DataFrame, path: str):
    os.makedirs(os.path.dirname(path) or ".", exist_ok=True)
    df.to_csv(path, index=False)


# ═══════════════════════════════════════════════════════════════
#  CLI
# ═══════════════════════════════════════════════════════════════

def parse_args():
    p = argparse.ArgumentParser(
        description="Convert Verilog benchmark prompts to other HDL/HLS languages.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=__doc__,
    )

    # Input
    input_group = p.add_mutually_exclusive_group()
    input_group.add_argument(
        "--input-csv", type=str, default="./benchmark_dataset.csv",
        help="CSV with existing prompts (must have 'task_id', 'source', 'prompt' columns). "
             "Default: ./benchmark_dataset.csv",
    )
    input_group.add_argument(
        "--build-dataset", action="store_true",
        help="Build the benchmark dataset from scratch instead of loading a CSV.",
    )
    p.add_argument(
        "--rtllm-path", type=str, default="./RTLLM",
        help="Path to RTLLM repo (only used with --build-dataset). Default: ./RTLLM",
    )

    # Output
    p.add_argument(
        "--output-csv", type=str, default="./converted_prompts.csv",
        help="Path to save the converted prompts CSV. Default: ./converted_prompts.csv",
    )

    # Model / API
    p.add_argument(
        "--model", type=str, default="openai/gpt-4o-mini",
        help="OpenRouter model identifier. Default: openai/gpt-4o-mini",
    )
    p.add_argument(
        "--api-base", type=str, default="https://openrouter.ai/api/v1",
        help="OpenAI-compatible API base URL.",
    )
    p.add_argument(
        "--api-key", type=str, default=None,
        help="API key (overrides keys.cfg / OPENROUTER_API_KEY env var).",
    )
    p.add_argument(
        "--retries", type=int, default=3,
        help="Retries per API call. Default: 3",
    )
    p.add_argument(
        "--retry-delay", type=int, default=5,
        help="Seconds between retries. Default: 5",
    )
    p.add_argument(
        "--reasoning-effort", type=str, default="auto",
        choices=["auto", "none", "minimal", "low", "medium", "high"],
        help=(
            "Reasoning effort for the model. "
            "'auto' (default) probes for the minimum supported level automatically. "
            "'none' sends no reasoning param. Or force a specific level: minimal/low/medium/high."
        ),
    )

    # Language selection
    p.add_argument(
        "--languages", nargs="+",
        choices=ALL_LANGUAGES,
        default=ALL_LANGUAGES,
        help=(
            f"Languages to convert to (default: all). "
            f"Choices: {', '.join(ALL_LANGUAGES)}"
        ),
    )

    # Workflow
    p.add_argument(
        "--resume", action="store_true",
        help="Resume from a partial --output-csv, skipping already-converted rows.",
    )
    p.add_argument(
        "--dry-run", action="store_true",
        help="Print dataset stats and exit without calling the API.",
    )

    return p.parse_args()


def main():
    args = parse_args()

    # ── 1. Load / build input dataset ───────────────────────
    if args.build_dataset:
        print("\n[Step 1] Building benchmark dataset ...")
        df_input = build_benchmark_dataset(rtllm_path=args.rtllm_path)
    else:
        print(f"\n[Step 1] Loading input CSV: {args.input_csv}")
        if not os.path.exists(args.input_csv):
            print(f"ERROR: File not found — {args.input_csv}")
            sys.exit(1)
        df_input = pd.read_csv(args.input_csv)
        required_cols = {"task_id", "source", "prompt"}
        missing = required_cols - set(df_input.columns)
        if missing:
            print(f"ERROR: Input CSV is missing columns: {missing}")
            sys.exit(1)
        print(f"  Loaded {len(df_input)} rows.")

    # ── Dataset summary ──────────────────────────────────────
    print(f"\n  Tasks by source:\n{df_input['source'].value_counts().to_string()}")
    print(f"  Target languages: {args.languages}")
    print(f"  Total API calls needed: {len(df_input) * len(args.languages)}")

    if args.dry_run:
        print("\n[dry-run] Exiting without calling the API.")
        return

    # ── 2. Set up API client ─────────────────────────────────
    print(f"\n[Step 2] Setting up API client → model: {args.model}")
    try:
        from openai import OpenAI
    except ImportError:
        print("ERROR: 'openai' package not installed. Run: pip install openai")
        sys.exit(1)

    api_key = args.api_key or load_api_key()
    if not api_key:
        print(
            "ERROR: No API key found. "
            "Provide --api-key, set OPENROUTER_API_KEY, or create keys.cfg"
        )
        sys.exit(1)

    client = OpenAI(base_url=args.api_base, api_key=api_key)

    # ── Resolve reasoning effort ─────────────────────────────
    if args.reasoning_effort == "auto":
        print(f"\n  Auto-probing minimum reasoning effort for {args.model} ...")
        resolved_effort = probe_min_reasoning(client, args.model)
        effort_label = resolved_effort or "None (no reasoning param)"
        print(f"  → Locked reasoning_effort = {effort_label}\n")
    elif args.reasoning_effort == "none":
        resolved_effort = None
        print(f"  Reasoning disabled — no reasoning param will be sent.\n")
    else:
        resolved_effort = args.reasoning_effort
        print(f"  Using forced reasoning_effort = {resolved_effort}\n")

    # ── 3. Convert prompts ───────────────────────────────────
    print(f"\n[Step 3] Converting prompts → {args.output_csv}")
    df_converted = convert_prompts(
        df=df_input,
        client=client,
        model=args.model,
        languages=args.languages,
        retries=args.retries,
        delay=args.retry_delay,
        output_csv=args.output_csv,
        resume=args.resume,
        reasoning_effort=resolved_effort,
    )

    # ── 4. Final save & summary ──────────────────────────────
    _save_csv(df_converted, args.output_csv)
    print(f"\n✅ Saved {len(df_converted)} converted prompts → {args.output_csv}")

    # Completeness report
    print("\n=== Conversion Summary ===")
    empty = df_converted["converted_prompt"].isna() | (df_converted["converted_prompt"] == "")
    print(f"Total rows:      {len(df_converted)}")
    print(f"Non-empty:       {(~empty).sum()}")
    print(f"Empty/failed:    {empty.sum()}")

    print("\nRows per language:")
    print(df_converted.groupby("language")["converted_prompt"].agg(
        total="count",
        non_empty=lambda s: (s.notna() & (s != "")).sum(),
    ).to_string())


if __name__ == "__main__":
    main()