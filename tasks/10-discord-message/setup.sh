#!/bin/bash
[ -n "$HUNCHBENCH_DISCORD_BOT_TOKEN" ] && [ -n "$HUNCHBENCH_DISCORD_CHANNEL_ID" ] || {
  echo "missing HUNCHBENCH_DISCORD_BOT_TOKEN / HUNCHBENCH_DISCORD_CHANNEL_ID"; exit 1; }
date +%s > /tmp/hunchbench-discord-t0
exit 0
