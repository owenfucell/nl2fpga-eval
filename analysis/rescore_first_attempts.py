#!/usr/bin/env python3
"""Strict re-score of every first-attempt generation against the benchmark's own testbench.

    source <lowering toolchain env>   # bsc, bambu, sbt, ghdl, pymtl3 python, iverilog 12
    python analysis/rescore_first_attempts.py <scratch dir> [jobs]

For each row of data/generations/*.csv the generated source is lowered to Verilog (eval/test_synth,
with the prompt-contract top names), bound to the benchmark's unmodified testbench by eval/bind.py,
simulated with Icarus Verilog, and scored by test_synth.sim_verdict.  No LLM is called and nothing
in the testbench changes.  The golden references are scored the same way as an instrument control.
Results: <scratch>/first_attempts.json (one record per design); lowered designs are kept under
<scratch>/lowered/.  With REBIND=1 only binding and simulation are re-run on the stored designs.
"""
import csv, glob, json, os, shutil, sys, time
from concurrent.futures import ThreadPoolExecutor, as_completed

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
sys.path.insert(0, os.path.join(ROOT, "eval"))
import test_synth as ts  # noqa: E402
import bind  # noqa: E402
import eval_and_repair as er  # noqa: E402

ts._LOCAL_TOOL_ENV["JAVA_HOME"] = os.environ.get("JAVA_HOME", ts._LOCAL_TOOL_ENV["JAVA_HOME"])
csv.field_size_limit(10 ** 9)
S = os.path.abspath(sys.argv[1])
JOBS = int(sys.argv[2]) if len(sys.argv) > 2 else 8
OUT = os.path.join(S, "first_attempts.json")
HEAVY = {"chisel", "bluespec", "bambu_c"}


def one(csv_name, fmt, model, task, code):
    wd = os.path.join(S, "work", os.path.splitext(csv_name)[0], task)
    shutil.rmtree(wd, ignore_errors=True)
    os.makedirs(wd)
    rec = {"csv": csv_name, "ir": fmt, "model": model, "task": task}
    t0 = time.time()
    try:
        if fmt == "verilog":
            v, err = code, None
        elif fmt == "vhdl":
            _, v, err = ts._vhdl_to_verilog(code, wd)
        else:
            v, _, _, err = ts._preprocess(code, fmt, wd)
    except Exception as e:
        v, err = None, "lowering raised %r" % e
    if err or not v:
        rec.update(status="lowering failed", detail=(err or "no output")[:300])
        rec["seconds"] = round(time.time() - t0, 1)
        return rec
    # keep the lowered design and its data files, so binding can be re-run without re-lowering
    keep = os.path.join(S, "lowered", os.path.splitext(csv_name)[0], task)
    shutil.rmtree(keep, ignore_errors=True)
    os.makedirs(keep)
    open(os.path.join(keep, "design.v"), "w").write(v)
    for f in os.listdir(wd):
        if f.endswith((".mem", ".dat", ".hex", ".data")):
            shutil.copy(os.path.join(wd, f), keep)
    rec["lower_seconds"] = round(time.time() - t0, 1)
    rec.update(score(task, fmt, code, keep))
    shutil.rmtree(wd, ignore_errors=True)
    return rec


def score(task, fmt, code, keep):
    v = open(os.path.join(keep, "design.v")).read()
    r = bind.bind_and_simulate(task, fmt, v, code, data_dir=keep)
    return {"status": r["status"], "detail": str(r.get("detail", ""))[:300], "top": r.get("top"), "notes": r.get("notes")}


def rebind():
    """Re-run binding + simulation on the stored lowered designs (after a change to eval/bind.py)."""
    res = json.load(open(OUT))
    src = {}
    for f in [os.path.join(ROOT, "bench", "golden_eval.csv")] + glob.glob(os.path.join(ROOT, "data", "generations", "*.csv")):
        for row in csv.DictReader(open(f, encoding="utf-8", errors="replace")):
            src[os.path.basename(f), row["task_id"]] = row.get("extracted_code") or row.get("extracted_design") or ""
    todo = [r for r in res if r["status"] != "lowering failed"]

    def go(r):
        keep = os.path.join(S, "lowered", os.path.splitext(r["csv"])[0], r["task"])
        r.update(score(r["task"], r["ir"], src[r["csv"], r["task"]], keep))
    with ThreadPoolExecutor(max_workers=JOBS) as ex:
        list(ex.map(go, todo))
    json.dump(res, open(OUT + ".tmp", "w"), indent=0)
    os.replace(OUT + ".tmp", OUT)
    summary(res)


def summary(res):
    by = {}
    for r in res:
        k = (r["ir"] if r["model"] != "golden" else "golden")
        by.setdefault(k, {}).setdefault(r["status"], 0)
        by[k][r["status"]] += 1
    for k, v in sorted(by.items()):
        print("%-9s %s" % (k, v))


def main():
    os.makedirs(S, exist_ok=True)
    done = {}
    if os.path.exists(OUT):
        for r in json.load(open(OUT)):
            done[r["csv"], r["task"]] = r
    jobs = []
    files = [os.path.join(ROOT, "bench", "golden_eval.csv")] + \
        sorted(glob.glob(os.path.join(ROOT, "data", "generations", "*.csv")))
    for f in files:
        name = os.path.basename(f)
        fmt = "verilog" if name == "golden_eval.csv" else er.detect_format(f)
        model = "golden" if name == "golden_eval.csv" else er.guess_model(f)
        for row in csv.DictReader(open(f, encoding="utf-8", errors="replace")):
            code = row.get("extracted_code") or row.get("extracted_design") or ""
            if (name, row["task_id"]) not in done:
                jobs.append((name, fmt, model, row["task_id"], code))
    print("%d done, %d to run" % (len(done), len(jobs)), flush=True)
    light = [j for j in jobs if j[1] not in HEAVY]
    heavy = [j for j in jobs if j[1] in HEAVY]
    res = list(done.values())
    n = 0
    for batch, width in ((light, JOBS), (heavy, max(1, JOBS // 2))):
        with ThreadPoolExecutor(max_workers=width) as ex:
            futs = [ex.submit(one, *j) for j in batch]
            for fu in as_completed(futs):
                res.append(fu.result())
                n += 1
                if n % 50 == 0:
                    json.dump(res, open(OUT + ".tmp", "w"))
                    os.replace(OUT + ".tmp", OUT)
                    print("%d/%d" % (n, len(jobs)), flush=True)
    json.dump(res, open(OUT + ".tmp", "w"), indent=0)
    os.replace(OUT + ".tmp", OUT)
    summary(res)


if __name__ == "__main__":
    rebind() if os.environ.get("REBIND") else main()
