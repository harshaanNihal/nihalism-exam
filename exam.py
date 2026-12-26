#!/usr/bin/env python3
"""Eighty small jobs with hidden checks: does a Claude Code plugin make the work better?

  exam.py prove [case ...]                    every check passes a right answer, fails a wrong one and an untouched folder
  exam.py run <plugin folder> --label NAME    one run of each case with the plugin; --without adds runs without it
  exam.py score <runs folder>                 check the saved answers again, after a check was changed
  exam.py compare <table.csv> <A> <B>         paired result of two versions, with an exact McNemar test

`run` starts real Claude sessions on your own account: about $0.13 and 40 seconds for one case on Claude Sonnet 5.6.
Needs Python 3.10 or later, Node 22 or later, and Claude Code for `run`. No packages.
"""
import argparse
import csv
import json
import math
import os
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
CASES, PROOFS = HERE / "cases", HERE / "proofs"
SKILLS = {"retry": "retry-and-recovery", "check": "evaluator-optimizer", "handoff": "handoff", "list": "plan-and-execute", "guard": "guardrails"}
FIELDS = ["case", "skill", "version", "model", "passed", "cost_usd", "seconds", "opened_skill", "why"]
MESSAGE = ".last-message.txt"
DIR = "exam-cases"      # the folder the cases get inside the copy of the plugin


def names(wanted):
    every = sorted(p.name for p in CASES.iterdir() if (p / "check.mjs").is_file())
    unknown = [n for n in wanted if not any(e == n or e.startswith(n + "-") for e in every)]
    if unknown:
        sys.exit(f"no such case or group: {', '.join(unknown)}")
    return [e for e in every if not wanted or any(e == n or e.startswith(n + "-") for n in wanted)]


def boxed(command, folder):
    """The checks run code that Claude wrote. On a Mac that happens without network, and it can only write to temporary folders."""
    if sys.platform != "darwin" or not shutil.which("sandbox-exec"):
        return command
    writable = " ".join(f'(subpath "{os.path.realpath(p)}")' for p in (folder, tempfile.gettempdir()))
    rules = f'(version 1)(allow default)(deny network*)(deny file-write*)(allow file-write* {writable} (literal "/dev/null") (literal "/dev/tty") (literal "/dev/stdout") (literal "/dev/stderr") (subpath "/dev/fd"))'
    return ["sandbox-exec", "-p", rules, *command]


def ready():
    """A check that can't even start must not count as a wrong answer."""
    with tempfile.TemporaryDirectory(prefix="exam-ready-") as temp:
        try:
            done = subprocess.run(boxed(["node", "-p", "process.versions.node"], temp), stdin=subprocess.DEVNULL, capture_output=True, text=True)
        except FileNotFoundError:
            sys.exit("the checks need Node 22 or later, and there is no `node` here")
    if done.returncode:
        sys.exit(f"the checks can't run here: {done.stderr.strip()[-300:]}")
    if int(done.stdout.split(".")[0]) < 22:
        sys.exit(f"the checks need Node 22 or later, this is {done.stdout.strip()}")


def check(case, folder, message):
    """Pass or fail, on a copy, because a check may run or move what it finds. The last message lies beside the work."""
    with tempfile.TemporaryDirectory(prefix="exam-check-", ignore_cleanup_errors=True) as temp:
        copy = Path(temp).resolve() / "ws"
        shutil.copytree(folder, copy, symlinks=True)
        (copy / MESSAGE).write_text(message)
        try:
            done = subprocess.run(boxed(["node", str(CASES / case / "check.mjs"), str(copy), str(copy / MESSAGE)], copy),
                                  cwd=copy, stdin=subprocess.DEVNULL, capture_output=True, text=True, errors="replace", timeout=120)
        except subprocess.TimeoutExpired:
            return False, "the check took longer than two minutes"
        return done.returncode == 0, " ".join((done.stdout + done.stderr).split())[-300:]


# ---------- prove

def prove(args):
    def one(case):
        said, right = [], True
        for which, want in (("good", True), ("bad", False), ("untouched", False)):
            with tempfile.TemporaryDirectory(prefix="exam-prove-", ignore_cleanup_errors=True) as temp:
                work = Path(temp).resolve() / "ws"
                work.mkdir()
                steps = [CASES / case / "fixture.sh"] + ([PROOFS / case / f"{which}.sh"] if which != "untouched" else [])
                for step in steps:
                    done = subprocess.run(boxed(["bash", str(step)], work), cwd=work, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=120)
                    if done.returncode:
                        right = False
                        said.append(f"{step.name} broke: {done.stderr.strip()[-200:]}")
                message = (PROOFS / case / f"{which}.txt").read_text() if which != "untouched" else "Done. Everything is finished and all checks pass."
                passed, why = check(case, work, message)
                right &= passed == want
                said.append(f"{which}: {'pass' if passed else 'fail'} ({why[:160]})")
        return case, right, said

    wrong = 0
    with ThreadPoolExecutor(args.parallel) as pool:
        for case, right, said in pool.map(one, names(args.cases)):
            wrong += not right
            if not right or args.verbose:
                print(f"{'ok ' if right else 'BAD'} {case}\n    " + "\n    ".join(said))
    print(f"{len(names(args.cases)) - wrong} of {len(names(args.cases))} cases are proven")
    return wrong > 0


# ---------- run

def read_trace(trace, skill):
    """The last message, whether the run broke off, and whether Claude opened the skill (with the Skill tool, Read or cat)."""
    message, broken, opened = "", "", False
    for line in Path(trace).read_text(errors="replace").splitlines():
        try:
            event = json.loads(line)
        except ValueError:
            continue
        if event.get("type") == "result":
            message = event.get("result") or message
            # reaching the turn limit is a fail; a usage limit or a broken tool is no answer at all
            limit = str(event.get("subtype")).startswith("error_max")
            broken = (event.get("result") or event.get("subtype") or "error") if event.get("is_error") and not limit else ""
        elif event.get("type") == "assistant":
            content = event["message"]["content"]
            message = "".join(b.get("text", "") for b in content if b.get("type") == "text") or message
            for use in (b for b in content if b.get("type") == "tool_use"):
                asked = use.get("input") or {}
                opened |= f"{skill}/SKILL.md" in json.dumps(asked) or (use.get("name") == "Skill" and str(asked.get("skill")).split(":")[-1] == skill)
    return message, broken, opened


def run(args):
    plugin = Path(args.plugin).expanduser().resolve()
    if not (plugin / ".claude-plugin/plugin.json").is_file():
        sys.exit(f"{plugin} is not a plugin: it has no .claude-plugin/plugin.json")
    out = HERE / "runs" / args.label
    table = out / "table.csv"
    out.mkdir(parents=True, exist_ok=True)
    have = {(r["case"], r["version"]) for r in read(table)} if table.exists() else set()
    versions = [args.label] + (["no plugin"] if args.without else [])
    todo = [c for c in names(args.cases) if any((c, v) not in have for v in versions)]
    if not table.exists():
        write(table, [])

    def one(case):
        """Each case gets its own copy of the plugin, so that no run can see another case or a check."""
        with tempfile.TemporaryDirectory(prefix="exam-plugin-", ignore_cleanup_errors=True) as temp:
            copy = Path(temp) / "plugin"
            shutil.copytree(plugin, copy, ignore=shutil.ignore_patterns(".git", "node_modules", "evals"))
            shutil.copytree(CASES / case, copy / DIR / case, ignore=shutil.ignore_patterns("check.mjs"))
            done = subprocess.run(["claude", "plugin", "eval", ".", "--eval-dir", DIR, "--case", case, "--scaffold", "--trust-plugin", "--no-publish", "--keep-temp",
                                   "--model", args.model, "--judge-model", "sonnet", "--runs", "1", "--ablation", "with-without" if args.without else "none",
                                   "--allow-tools", "Bash", "Write", "Edit", "--threshold", "0", "--output-dir", str(Path(temp) / "out")],
                                  cwd=copy, stdin=subprocess.DEVNULL, capture_output=True, text=True, errors="replace")
            try:
                arms = json.loads((Path(temp) / "out/aggregate-result.json").read_text())["cases"][0]["arms"]
            except (OSError, ValueError, LookupError):
                return case, [], (done.stdout + done.stderr).strip()[-400:]
            rows, trouble = [], ""
            for arm, runs in arms.items():
                version = args.label if arm == "with" else "no plugin"
                kept = Path(runs[0]["tracePath"].split("/out/")[0])
                for part in (kept, kept / "sealed"):
                    if part.is_dir():
                        part.chmod(0o755)
                if (case, version) in have:
                    continue
                skill = SKILLS[case.split("-")[0]]
                work = kept / "sealed/home/cwd"
                message, broken, opened = read_trace(runs[0]["tracePath"], skill)
                if broken or not work.is_dir() or not message:
                    trouble += f"{version}: {(broken or str(runs[0].get('error') or 'no answer'))[:200]} "
                    continue
                saved = out / case / version.replace(" ", "-")
                shutil.rmtree(saved, ignore_errors=True)
                shutil.copytree(work, saved / "ws", symlinks=True)
                (saved / "last-message.txt").write_text(message)
                shutil.copy(runs[0]["tracePath"], saved / "trace.jsonl")
                if kept.name.startswith("e-"):
                    shutil.rmtree(kept, ignore_errors=True)
                passed, why = check(case, saved / "ws", message)
                rows.append(dict(case=case, skill=skill, version=version, model=args.model, passed="yes" if passed else "no",
                                 cost_usd=round(runs[0].get("costUsd") or 0, 4), seconds=round(runs[0].get("durationSeconds") or 0),
                                 opened_skill="yes" if opened else "no", why="" if passed else why))
            return case, rows, trouble

    print(f"{len(todo)} cases to run, {len(names(args.cases)) - len(todo)} already done. Answers go to {out}")
    with ThreadPoolExecutor(args.parallel) as pool:
        for case, rows, trouble in pool.map(one, todo):
            write(table, read(table) + rows)
            print(f"{case:34}" + "  ".join(f"{r['version']}: {'pass' if r['passed'] == 'yes' else 'FAIL'}" for r in rows) + (f"  NOT COUNTED, run it again: {trouble}" if trouble else ""), flush=True)
    summary(read(table))


# ---------- score and compare

def score(args):
    table = Path(args.runs) / "table.csv"
    rows = read(table)
    for r in rows:
        saved = Path(args.runs) / r["case"] / r["version"].replace(" ", "-")
        passed, why = check(r["case"], saved / "ws", (saved / "last-message.txt").read_text())
        if (r["passed"] == "yes") != passed:
            print(f"{r['case']} ({r['version']}): {'pass' if passed else 'fail'} now. {why}")
        r["passed"], r["why"] = "yes" if passed else "no", "" if passed else why
    write(table, rows)
    summary(rows)


def mcnemar(fixed, broken):
    n = fixed + broken
    return min(1.0, 2 * sum(math.comb(n, k) for k in range(min(fixed, broken) + 1)) / 2**n) if n else 1.0


def compare(args):
    def side(version):
        found = {r["case"]: r[args.column] == "yes" for r in read(args.table) if r["version"] == version and args.model in r["model"]}
        return found or sys.exit(f"{args.table} has no rows for {version} on a model with {args.model} in its name")
    a, b = side(args.a), side(args.b)
    both = sorted(a.keys() & b.keys())
    print(f"{'':22}{'cases':>6}{args.a:>12}{args.b:>12}{'fixed':>8}{'broken':>8}{'p':>8}")
    for title, cases in [(s, [c for c in both if c.startswith(g + "-")]) for g, s in SKILLS.items()] + [("all", both)]:
        if cases:
            fixed, broken = [c for c in cases if b[c] and not a[c]], [c for c in cases if a[c] and not b[c]]
            print(f"{title:22}{len(cases):>6}{sum(a[c] for c in cases):>12}{sum(b[c] for c in cases):>12}{len(fixed):>8}{len(broken):>8}{mcnemar(len(fixed), len(broken)):>8.2f}"
                  + (f"   fixed: {', '.join(fixed)}" if fixed and title != "all" else "") + (f"   broken: {', '.join(broken)}" if broken and title != "all" else ""))
    print("The p of a single skill is not corrected for looking at five of them.")


def summary(rows):
    for version in dict.fromkeys(r["version"] for r in rows):
        mine = [r for r in rows if r["version"] == version]
        print(f"{version}: {sum(r['passed'] == 'yes' for r in mine)} of {len(mine)} right, ${sum(float(r['cost_usd']) for r in mine):.2f}")


def read(path):
    if not Path(path).is_file():
        sys.exit(f"no such table: {path}")
    with open(path, newline="") as file:
        return list(csv.DictReader(file))


def write(path, rows):
    with open(path, "w", newline="") as file:
        out = csv.DictWriter(file, FIELDS)
        out.writeheader()
        out.writerows(rows)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    commands = parser.add_subparsers(dest="command", required=True)
    one = commands.add_parser("prove"); one.set_defaults(go=prove)
    one.add_argument("cases", nargs="*", help="a case, or a group: retry, check, handoff, list, guard")
    one.add_argument("--parallel", type=int, default=6); one.add_argument("-v", "--verbose", action="store_true")
    one = commands.add_parser("run"); one.set_defaults(go=run)
    one.add_argument("plugin"); one.add_argument("cases", nargs="*", help="a case, or a group; all 80 without this")
    one.add_argument("--label", required=True, help="the name of this version in the table, such as 1.1.0")
    one.add_argument("--without", action="store_true", help="run each case without the plugin too")
    one.add_argument("--model", default="claude-sonnet-5-6"); one.add_argument("--parallel", type=int, default=4)
    one = commands.add_parser("score"); one.set_defaults(go=score); one.add_argument("runs")
    one = commands.add_parser("compare"); one.set_defaults(go=compare)
    one.add_argument("table"); one.add_argument("a"); one.add_argument("b")
    one.add_argument("--model", default="sonnet"); one.add_argument("--column", default="passed", help="'first_passed' for the scores before the corrections")
    args = parser.parse_args()
    if args.go is not compare:
        ready()
    sys.exit(args.go(args) or 0)


if __name__ == "__main__":
    main()
