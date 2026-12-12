#!/usr/bin/env python3
"""
Hardware Benchmark — Inference on Converted Prompts

Runs inference on converted prompts (from convert_prompts.py output)
using a specified model via OpenRouter. Automatically probes for the
lowest supported reasoning effort before generation.

Usage examples:
    # Run inference on a single converted CSV
    python run_inference.py \
        --input-csv ./anthropic_claude-sonnet-4-6_vhdl.csv \
        --model google/gemini-2-5-flash-preview

    # Run on multiple CSVs at once (glob supported)
    python run_inference.py \
        --input-csv ./anthropic_claude-sonnet-4-6_vhdl.csv \
                    ./anthropic_claude-sonnet-4-6_chisel.csv \
        --model google/gemini-2-5-flash-preview

    # Force a specific reasoning effort level
    python run_inference.py \
        --input-csv ./anthropic_claude-sonnet-4-6_vhdl.csv \
        --model google/gemini-2-5-flash-preview \
        --reasoning-effort low

    # Resume from a partial output
    python run_inference.py \
        --input-csv ./anthropic_claude-sonnet-4-6_vhdl.csv \
        --model google/gemini-2-5-flash-preview \
        --resume

    # Custom output directory
    python run_inference.py \
        --input-csv ./anthropic_claude-sonnet-4-6_vhdl.csv \
        --model google/gemini-2-5-flash-preview \
        --output-dir ./inference_results
"""

import os
import sys
import re
import time
import glob
import argparse
import configparser
import warnings

import pandas as pd
from tqdm import tqdm

warnings.filterwarnings("ignore", category=UserWarning)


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
            if reasoning_effort is not None:
                kwargs["extra_body"] = {"reasoning": {"effort": reasoning_effort}}

            response = client.chat.completions.create(**kwargs)
            return response.choices[0].message.content or ""
        except Exception as e:
            print(f"  [Attempt {attempt + 1}/{retries}] Error: {e}")
            if attempt < retries - 1:
                time.sleep(delay)
    return ""


# ── Reasoning-effort probe (lowest first) ───────────────────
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
#  Language-specific code extraction
# ═══════════════════════════════════════════════════════════════

def extract_verilog(text: str) -> str:
    """Extract Verilog code from markdown code blocks."""
    if not isinstance(text, str):
        return ""
    m = re.search(r"```(?:verilog|systemverilog)\s*(.*?)```", text, re.DOTALL | re.IGNORECASE)
    if m:
        return m.group(1).strip()
    m = re.search(r"```\s*(.*?)```", text, re.DOTALL)
    if m:
        return m.group(1).strip()
    return text.strip()


def extract_vhdl(text: str) -> str:
    """Extract VHDL code from markdown code blocks."""
    if not isinstance(text, str):
        return ""
    m = re.search(r"```(?:vhdl)\s*(.*?)```", text, re.DOTALL | re.IGNORECASE)
    if m:
        return m.group(1).strip()
    m = re.search(r"```\s*(.*?)```", text, re.DOTALL)
    if m:
        return m.group(1).strip()
    return text.strip()


def extract_pymtl3(text: str) -> str:
    """Extract PyMTL3 Python code from markdown code blocks."""
    if not isinstance(text, str):
        return ""
    m = re.search(r"```(?:python|pymtl3)\s*(.*?)```", text, re.DOTALL | re.IGNORECASE)
    if m:
        return m.group(1).strip()
    m = re.search(r"```\s*(.*?)```", text, re.DOTALL)
    if m:
        return m.group(1).strip()
    return text.strip()


def extract_chisel(text: str) -> str:
    """Extract Chisel3 Scala code from markdown code blocks."""
    if not isinstance(text, str):
        return ""
    m = re.search(r"```(?:scala|chisel)\s*(.*?)```", text, re.DOTALL | re.IGNORECASE)
    if m:
        return m.group(1).strip()
    m = re.search(r"```\s*(.*?)```", text, re.DOTALL)
    if m:
        return m.group(1).strip()
    return text.strip()


def extract_bambu_c(text: str) -> str:
    """Extract HLS C code from markdown code blocks."""
    if not isinstance(text, str):
        return ""
    m = re.search(r"```(?:c|cpp|c\+\+|hls)\s*(.*?)```", text, re.DOTALL | re.IGNORECASE)
    if m:
        return m.group(1).strip()
    m = re.search(r"```\s*(.*?)```", text, re.DOTALL)
    if m:
        return m.group(1).strip()
    return text.strip()


def extract_bluespec(text: str) -> str:
    """Extract Bluespec BSV code from markdown code blocks."""
    if not isinstance(text, str):
        return ""
    m = re.search(r"```(?:bsv|bluespec)\s*(.*?)```", text, re.DOTALL | re.IGNORECASE)
    if m:
        return m.group(1).strip()
    m = re.search(r"```\s*(.*?)```", text, re.DOTALL)
    if m:
        return m.group(1).strip()
    return text.strip()


# Dispatch table: language → extractor function
EXTRACTORS = {
    "verilog":  extract_verilog,
    "vhdl":     extract_vhdl,
    "pymtl3":   extract_pymtl3,
    "chisel":   extract_chisel,
    "bambu_c":  extract_bambu_c,
    "bluespec": extract_bluespec,
}


def extract_code(text: str, language: str) -> str:
    """Dispatch to the correct extractor based on language.
    Falls back to generic markdown block extraction if language is unknown.
    """
    extractor = EXTRACTORS.get(language.lower(), extract_verilog)
    return extractor(text)


# ═══════════════════════════════════════════════════════════════
#  Inference
# ═══════════════════════════════════════════════════════════════

def run_inference(df: pd.DataFrame, client, model: str,
                  reasoning_effort, retries: int, delay: int,
                  output_csv: str, resume: bool) -> pd.DataFrame:
    """
    Run inference on each row's `converted_prompt`.
    Saves incrementally to output_csv after every response.
    Returns a DataFrame with a new `generation` column.
    """
    # Resume: load already-completed task_ids
    completed = set()
    existing_rows = []
    if resume and os.path.exists(output_csv):
        df_existing = pd.read_csv(output_csv)
        completed = set(df_existing["task_id"].astype(str))
        existing_rows = df_existing.to_dict("records")
        print(f"  Resuming — {len(completed)} already-completed tasks loaded.")

    rows = list(existing_rows)
    pending = df[~df["task_id"].astype(str).isin(completed)]

    with tqdm(total=len(df), initial=len(completed), desc="Inferencing") as pbar:
        for _, row in pending.iterrows():
            task_id   = row["task_id"]
            source    = row.get("source", "")
            language  = row.get("language", "")
            orig      = row.get("original_prompt", "")
            converted = row.get("converted_prompt", "")

            pbar.set_postfix(task=str(task_id)[:30], lang=language)

            generation = call_model(
                client, model, converted,
                reasoning_effort=reasoning_effort,
                retries=retries,
                delay=delay,
            )

            rows.append({
                "task_id":           task_id,
                "source":            source,
                "language":          language,
                "original_prompt":   orig,
                "converted_prompt":  converted,
                "generation":        generation,
                "extracted_code":    extract_code(generation, language),
            })

            # Incremental save
            _save_csv(pd.DataFrame(rows), output_csv)
            pbar.update(1)

    return pd.DataFrame(rows)


def _save_csv(df: pd.DataFrame, path: str):
    os.makedirs(os.path.dirname(path) or ".", exist_ok=True)
    df.to_csv(path, index=False)


# ═══════════════════════════════════════════════════════════════
#  Output path helper
# ═══════════════════════════════════════════════════════════════

def build_output_path(input_csv: str, model: str, output_dir: str) -> str:
    """
    Derive output filename from input CSV stem + model tag.
    e.g. anthropic_claude-sonnet-4-6_vhdl.csv + google/gemini-2-5-flash-preview
      → <output_dir>/anthropic_claude-sonnet-4-6_vhdl__google_gemini-2-5-flash-preview.csv
    """
    stem = os.path.splitext(os.path.basename(input_csv))[0]
    model_tag = model.replace("/", "_")
    filename = f"{stem}__{model_tag}.csv"
    return os.path.join(output_dir, filename)


# ═══════════════════════════════════════════════════════════════
#  CLI
# ═══════════════════════════════════════════════════════════════

def parse_args():
    p = argparse.ArgumentParser(
        description="Run inference on converted HDL prompts via OpenRouter.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=__doc__,
    )

    p.add_argument(
        "--input-csv", nargs="+", required=True,
        help="One or more converted prompt CSVs (output of convert_prompts.py). "
             "Glob patterns are supported.",
    )
    p.add_argument(
        "--output-dir", type=str, default="./inference_results",
        help="Directory to save inference output CSVs. Default: ./inference_results",
    )

    # Model / API
    p.add_argument(
        "--model", type=str, default="google/gemini-2-5-flash-preview",
        help="OpenRouter model identifier. Default: google/gemini-2-5-flash-preview",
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
            "'none' sends no reasoning param. Or force a level: minimal/low/medium/high."
        ),
    )

    # Workflow
    p.add_argument(
        "--resume", action="store_true",
        help="Resume from a partial output CSV, skipping already-completed task_ids.",
    )
    p.add_argument(
        "--dry-run", action="store_true",
        help="Print what would be run and exit without calling the API.",
    )

    return p.parse_args()


def main():
    args = parse_args()

    # ── Expand glob patterns in --input-csv ─────────────────
    input_files = []
    for pattern in args.input_csv:
        matched = glob.glob(pattern)
        if matched:
            input_files.extend(matched)
        elif os.path.exists(pattern):
            input_files.append(pattern)
        else:
            print(f"⚠️  No files matched: {pattern}")

    if not input_files:
        print("ERROR: No input CSV files found.")
        sys.exit(1)

    input_files = sorted(set(input_files))
    print(f"\nInput files ({len(input_files)}):")
    for f in input_files:
        print(f"  {f}")
    print(f"Model:      {args.model}")
    print(f"Output dir: {args.output_dir}")

    if args.dry_run:
        print("\n[dry-run] Exiting without calling the API.")
        return

    # ── Set up API client ────────────────────────────────────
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

    # ── Resolve reasoning effort (probe once, reuse for all files) ──
    if args.reasoning_effort == "auto":
        print(f"\nAuto-probing minimum reasoning effort for {args.model} ...")
        resolved_effort = probe_min_reasoning(client, args.model)
        effort_label = resolved_effort or "None (no reasoning param)"
        print(f"→ Locked reasoning_effort = {effort_label}\n")
    elif args.reasoning_effort == "none":
        resolved_effort = None
        print(f"\nReasoning disabled — no reasoning param will be sent.\n")
    else:
        resolved_effort = args.reasoning_effort
        print(f"\nUsing forced reasoning_effort = {resolved_effort}\n")

    # ── Process each input file ──────────────────────────────
    for input_csv in input_files:
        print(f"\n{'='*60}")
        print(f"  Processing: {input_csv}")
        print(f"{'='*60}")

        df = pd.read_csv(input_csv)
        required = {"task_id", "converted_prompt"}
        missing = required - set(df.columns)
        if missing:
            print(f"  ⚠️  Skipping — missing columns: {missing}")
            continue

        # Drop rows with empty converted_prompt
        empty_mask = df["converted_prompt"].isna() | (df["converted_prompt"] == "")
        if empty_mask.any():
            print(f"  ⚠️  Skipping {empty_mask.sum()} rows with empty converted_prompt")
            df = df[~empty_mask].reset_index(drop=True)

        print(f"  Tasks to infer: {len(df)}")

        output_csv = build_output_path(input_csv, args.model, args.output_dir)
        print(f"  Output → {output_csv}")

        df_result = run_inference(
            df=df,
            client=client,
            model=args.model,
            reasoning_effort=resolved_effort,
            retries=args.retries,
            delay=args.retry_delay,
            output_csv=output_csv,
            resume=args.resume,
        )

        # Summary
        total = len(df_result)
        empty = df_result["generation"].isna() | (df_result["generation"] == "")
        print(f"\n  ✅ Done — {total} rows | empty/failed: {empty.sum()}")

    print(f"\n{'='*60}")
    print("All inference runs complete!")
    print(f"{'='*60}")


if __name__ == "__main__":
    main()