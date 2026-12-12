"""Mirror Codex lifecycle events into the owning tmux pane, without storing prompts."""
import json
import os
import re
import subprocess
import sys

STATES = {
    "SessionStart": "○ 待命",
    "UserPromptSubmit": "● 工作中",
    "PermissionRequest": "! 等待授权",
    "PostToolUse": "● 工作中",
    "Stop": "✓ 本轮完成",
    "Interrupt": "已中断",
    "SessionEnd": "",
}


def update():
    pane = os.getenv("TMUX_PANE", "")
    if not os.getenv("TMUX") or not re.fullmatch(r"%[0-9]+", pane) or os.getenv("HERDR_PANE_ID"):
        return
    data = json.load(sys.stdin)
    event = data.get("hook_event_name")
    if event not in STATES or data.get("agent_id"):
        return
    command = ["tmux", "set-option", "-p", "-t", pane]
    if STATES[event]:
        command.extend(["@codex_state", STATES[event]])
    else:
        command.extend(["-u", "@codex_state"])
    subprocess.run(command, capture_output=True, timeout=0.8)


if __name__ == "__main__":
    try:
        update()
    except (OSError, ValueError, subprocess.TimeoutExpired):
        pass
