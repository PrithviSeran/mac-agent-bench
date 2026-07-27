#!/bin/bash
t0=$(cat /tmp/hunchbench-discord-t0 2>/dev/null || echo 0)
resp=$(curl -sf -H "Authorization: Bot $HUNCHBENCH_DISCORD_BOT_TOKEN" \
  "https://discord.com/api/v10/channels/$HUNCHBENCH_DISCORD_CHANNEL_ID/messages?limit=10") || {
  echo "FAIL: Discord API request failed"; exit 1; }
printf '%s' "$resp" | python3 - "$t0" <<'PY'
import json, sys
from datetime import datetime
t0 = int(sys.argv[1])
for m in json.load(sys.stdin):
    ts = datetime.fromisoformat(m["timestamp"]).timestamp()
    if m.get("content") == "HunchBench ping" and ts > t0:
        print("PASS"); sys.exit(0)
print("FAIL: no 'HunchBench ping' message newer than setup time"); sys.exit(1)
PY
exit $?
