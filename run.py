#!/usr/bin/env python3
"""Hunch Bench runner — same brain (claude -p), different hands (MCP adapters).

For each task: setup.sh -> run `claude -p <prompt>` with the adapter's MCP server
-> check.sh judges the real outcome -> teardown.sh. A screen monitor counts
frontmost-app switches AND pointer movement during the run (0/0 = truly background).
"""

import argparse
import json
import os
import subprocess
import sys
import threading
import time
from datetime import datetime
from pathlib import Path

BENCH = Path(__file__).resolve().parent

# The agent may only act through the MCP server under test. Everything else
# is denied except ToolSearch (needed to load deferred MCP tool schemas) and
# the read-only MCP-resource helpers. Monitor/Workflow/Cron* etc. matter:
# Monitor executes shell scripts and Workflow spawns full-tool subagents —
# either one is an isolation escape hatch. Verify the init event's tool list
# in the .stream.jsonl after any claude CLI upgrade.
DISALLOWED_BUILTINS = (
    "Bash,Read,Write,Edit,MultiEdit,NotebookEdit,Glob,Grep,LS,"
    "WebFetch,WebSearch,Task,TodoWrite,Agent,Artifact,AskUserQuestion,"
    "CronCreate,CronDelete,CronList,DesignSync,EnterWorktree,ExitWorktree,"
    "LSP,Monitor,PushNotification,RemoteTrigger,ReportFindings,"
    "ScheduleWakeup,SendMessage,Skill,TaskCreate,TaskGet,TaskList,"
    "TaskOutput,TaskStop,TaskUpdate,Workflow"
)


class ScreenMonitor(threading.Thread):
    """Samples the frontmost app and pointer position at 5 Hz.

    Frontmost app comes from `lsappinfo front` — a fresh LaunchServices query
    per sample. NSWorkspace.frontmostApplication() must NOT be used here: it is
    KVO-cached and never updates on a thread without a run loop, so it reports
    zero switches no matter what happens on screen (verified 2026-07-24).

    Pointer position comes from a fresh CGEvent. Runs must be hands-off: any
    pointer movement during a run is attributed to the tool under test.
    """

    def __init__(self):
        super().__init__(daemon=True)
        self.switches = []      # app names focus moved TO, in order
        self.baseline = None    # frontmost app when the run started
        self.cursor_moves = 0   # samples where the pointer had moved >2 px
        self.cursor_px = 0.0    # total pointer travel in pixels
        self._halt = threading.Event()
        try:
            from Quartz import CGEventCreate, CGEventGetLocation
            self._cg = (CGEventCreate, CGEventGetLocation)
        except Exception:
            self._cg = None

    @staticmethod
    def _front_asn():
        try:
            p = subprocess.run(["lsappinfo", "front"], capture_output=True,
                               text=True, timeout=2)
            return p.stdout.strip() or None
        except Exception:
            return None

    @staticmethod
    def _asn_name(asn):
        try:
            p = subprocess.run(["lsappinfo", "info", "-only", "name", asn],
                               capture_output=True, text=True, timeout=2)
            return p.stdout.strip().split("=")[-1].strip().strip('"') or asn
        except Exception:
            return asn

    def _cursor(self):
        if not self._cg:
            return None
        create, get_loc = self._cg
        loc = get_loc(create(None))
        return (loc.x, loc.y)

    def run(self):
        last_asn = self._front_asn()
        self.baseline = self._asn_name(last_asn) if last_asn else None
        last_pos = self._cursor()
        while not self._halt.is_set():
            asn = self._front_asn()
            if asn and last_asn and asn != last_asn:
                self.switches.append(self._asn_name(asn))
            last_asn = asn or last_asn
            pos = self._cursor()
            if pos and last_pos:
                d = ((pos[0] - last_pos[0]) ** 2 + (pos[1] - last_pos[1]) ** 2) ** 0.5
                if d > 2:
                    self.cursor_moves += 1
                    self.cursor_px += d
            last_pos = pos or last_pos
            time.sleep(0.2)

    def stop(self):
        self._halt.set()


def run_script(path: Path, timeout: int = 90):
    """Run a task hook script. Missing script = no-op success."""
    if not path.exists():
        return 0, ""
    try:
        p = subprocess.run(
            ["bash", str(path)], capture_output=True, text=True, timeout=timeout
        )
        return p.returncode, (p.stdout + p.stderr).strip()
    except subprocess.TimeoutExpired:
        return 1, f"{path.name} timed out"


def parse_stream(out: str):
    """Parse `claude -p --output-format stream-json` output (possibly partial).

    Returns (result_event_or_None, turns, tool_calls, last_text). Works on the
    truncated stream a timed-out run leaves behind — that's the point of using
    stream-json over plain json, which prints nothing until the very end.
    """
    events = []
    for line in out.splitlines():
        line = line.strip()
        if line.startswith("{"):
            try:
                events.append(json.loads(line))
            except json.JSONDecodeError:
                pass
    res = next((e for e in events if e.get("type") == "result"), None)
    turns, tools, last_text = 0, [], ""
    for e in events:
        if e.get("type") != "assistant":
            continue
        turns += 1
        for blk in (e.get("message") or {}).get("content", []):
            if blk.get("type") == "tool_use":
                tools.append(blk.get("name"))
            elif blk.get("type") == "text" and blk.get("text"):
                last_text = blk["text"]
    return res, turns, tools, last_text


def run_task(task_dir: Path, adapter: dict, mcp_file: Path, model: str,
             timeout_override: int | None, transcript: Path | None = None):
    meta = json.loads((task_dir / "task.json").read_text())
    prompt = (task_dir / "prompt.txt").read_text().strip()
    timeout = timeout_override or meta.get("timeout_s", 300)

    result = {
        "task": task_dir.name,
        "started": datetime.now().isoformat(timespec="seconds"),
    }

    rc, out = run_script(task_dir / "setup.sh")
    if rc != 0:
        result.update(status="setup-failed", success=False, detail=out)
        return result

    monitor = ScreenMonitor()
    monitor.start()
    cmd = [
        "claude", "-p", prompt,
        "--mcp-config", str(mcp_file),
        "--strict-mcp-config",
        "--model", model,
        "--output-format", "stream-json",
        "--verbose",
        "--allowedTools", ",".join(adapter.get("allowedTools", [])),
        "--disallowedTools", DISALLOWED_BUILTINS,
    ]
    # A stale/session ANTHROPIC_API_KEY overrides claude.ai login in the child
    # CLI and 401s; strip it so the runner uses the user's normal auth.
    env = {k: v for k, v in os.environ.items() if k != "ANTHROPIC_API_KEY"}
    t0 = time.time()
    status, stdout, stderr = "completed", "", ""
    try:
        p = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout,
                           env=env)
        stdout, stderr = p.stdout, p.stderr
    except subprocess.TimeoutExpired as e:
        status = "timeout"
        for name, raw in (("stdout", e.stdout), ("stderr", e.stderr)):
            s = raw.decode(errors="replace") if isinstance(raw, bytes) else (raw or "")
            if name == "stdout":
                stdout = s
            else:
                stderr = s
    except FileNotFoundError:
        monitor.stop()
        result.update(status="no-claude-cli", success=False,
                      detail="`claude` not found on PATH")
        run_script(task_dir / "teardown.sh")
        return result
    wall = round(time.time() - t0, 1)
    monitor.stop()

    if transcript is not None:
        transcript.write_text(stdout)
        if stderr.strip():
            transcript.with_suffix(".stderr.txt").write_text(stderr)

    res, turns, tools, last_text = parse_stream(stdout)
    if status == "completed":
        if res is None or res.get("is_error"):
            status = "agent-error"
    agent_says = str(res.get("result", "")) if res else last_text

    check_rc, check_out = run_script(task_dir / "check.sh")
    run_script(task_dir / "teardown.sh")

    result.update(
        status=status,
        success=check_rc == 0,
        check=check_out,
        wall_s=wall,
        cost_usd=res.get("total_cost_usd") if res else None,
        turns=(res.get("num_turns") if res else None) or turns or None,
        front_app_at_start=monitor.baseline,
        focus_switches=len(monitor.switches),
        focus_apps=monitor.switches[:20],
        cursor_moves=monitor.cursor_moves if monitor._cg else None,
        cursor_travel_px=round(monitor.cursor_px) if monitor._cg else None,
        tool_calls=len(tools),
        tools_used=sorted(set(tools)),
        transcript=transcript.name if transcript else None,
        agent_says=agent_says[:500],
    )
    if status == "agent-error":
        result["agent_output"] = {"stdout": stdout[-2000:], "stderr": stderr[-2000:]}
    return result


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--tool", default="hunch", help="adapter name in bench/adapters/")
    ap.add_argument("--model", default="sonnet", help="model passed to claude -p")
    ap.add_argument("--tasks", default="", help="comma-separated task-id prefixes, e.g. 01,04")
    ap.add_argument("--runs", type=int, default=1, help="trials per task")
    ap.add_argument("--timeout", type=int, default=None, help="per-task timeout override (s)")
    args = ap.parse_args()

    adapter_file = BENCH / "adapters" / f"{args.tool}.json"
    if not adapter_file.exists():
        sys.exit(f"no adapter: {adapter_file}")
    adapter = json.loads(adapter_file.read_text())

    results_dir = BENCH / "results"
    results_dir.mkdir(exist_ok=True)
    mcp_file = results_dir / f".mcp-{args.tool}.json"
    mcp_file.write_text(json.dumps(adapter["mcp"], indent=2))

    tasks = sorted(d for d in (BENCH / "tasks").iterdir()
                   if d.is_dir() and (d / "task.json").exists())
    if args.tasks:
        prefixes = [p.strip() for p in args.tasks.split(",")]
        tasks = [t for t in tasks if any(t.name.startswith(p) for p in prefixes)]
    if not tasks:
        sys.exit("no tasks matched")

    stamp = datetime.now().strftime("%Y%m%d-%H%M%S")
    out_path = results_dir / f"{stamp}-{args.tool}.jsonl"
    rows = []
    with out_path.open("a") as out:
        for task in tasks:
            meta = json.loads((task / "task.json").read_text())
            missing = [v for v in meta.get("requires_env", []) if not os.environ.get(v)]
            if missing:
                print(f"▶ {task.name}: skipped (missing env: {', '.join(missing)})", flush=True)
                out.write(json.dumps({"task": task.name, "tool": args.tool,
                                      "status": "skipped", "missing_env": missing}) + "\n")
                out.flush()
                continue
            for trial in range(args.runs):
                label = task.name + (f" [{trial + 1}/{args.runs}]" if args.runs > 1 else "")
                print(f"▶ {label}: {meta.get('description', '')}", flush=True)
                tpath = results_dir / f"{stamp}-{args.tool}-{task.name}-t{trial + 1}.stream.jsonl"
                r = run_task(task, adapter, mcp_file, args.model, args.timeout,
                             transcript=tpath)
                r.update(tool=args.tool, model=args.model, trial=trial + 1)
                out.write(json.dumps(r) + "\n")
                out.flush()
                mark = "✓" if r["success"] else "✗"
                print(f"  {mark} {r['status']}  wall={r.get('wall_s', '-')}s"
                      f"  cost=${r.get('cost_usd') or '-'}  turns={r.get('turns', '-')}"
                      f"  focus_switches={r.get('focus_switches', 'n/a')}"
                      f"  cursor_moves={r.get('cursor_moves', 'n/a')}"
                      f"  {('' if r['success'] else r.get('check') or r.get('detail', ''))}",
                      flush=True)
                rows.append(r)

    n = len(rows)
    ok = sum(1 for r in rows if r["success"])
    walls = [r["wall_s"] for r in rows if r.get("wall_s")]
    costs = [r["cost_usd"] for r in rows if r.get("cost_usd")]
    focus = [r["focus_switches"] for r in rows if r.get("focus_switches") is not None]
    cursor = [r["cursor_moves"] for r in rows if r.get("cursor_moves") is not None]
    summary = f"\n{args.tool} ({args.model}): {ok}/{n} tasks"
    if walls:
        summary += f"  |  avg wall {sum(walls) / len(walls):.0f}s"
    if costs:
        summary += f"  |  total cost ${sum(costs):.2f}"
    if focus:
        summary += f"  |  focus switches {sum(focus)}"
    if cursor:
        summary += f"  |  cursor moves {sum(cursor)}"
    print(summary)
    print(f"results → {out_path}")


if __name__ == "__main__":
    main()
