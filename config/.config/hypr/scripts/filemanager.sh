#!/usr/bin/env bash

if pgrep -f "luciole" >/dev/null; then
  pkill -f "luciole"
else
  luciole &
fi
