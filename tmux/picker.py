"""Search tmux history or inspect foreground AI clients on this server."""
import os
import re
import shlex
import shutil
import subprocess
import sys


def tmux(*args):
    return subprocess.check_output(["tmux", *args], text=True, errors="replace")


def agent_status(command, pane, claude, codex):
    if command == "claude" or (claude and re.fullmatch(r"\d+\.\d+\.\d+", command)):
        name, state = "Claude", claude
    elif command == "codex":
        name, state = "Codex", codex
    else:
        return None
    # Older sessions may predate hooks. Mark screen-based estimates explicitly.
    if not state:
        screen = tmux("capture-pane", "-p", "-t", pane, "-S", "-8").strip().lower()
        if re.search(r"would you like to (run|proceed|make)|yes, proceed|allow once|是否允许", screen):
            state = "! 等待确认 (推测)"
        elif "esc to interrupt" in screen:
            state = "● 工作中 (推测)"
        else:
            state = "未知"
    return name, state


def rows(mode):
    fields = ("pane_id", "session_id", "window_id", "window_index", "pane_index",
              "pane_current_command", "@claude_state", "@codex_state", "session_name",
              "window_name", "pane_current_path")
    fmt = "\t".join("#{" + key + "}" for key in fields)
    for line in tmux("list-panes", "-a", "-F", fmt).splitlines():
        parts = line.split("\t", len(fields) - 1)
        if len(parts) != len(fields):
            continue
        pane, session, window, wi, pi, cmd, claude, codex, name, title, cwd = parts
        target = f"{session}:{window}.{pane}"
        label = f"{name}:{wi}.{pi} {title}"
        try:
            if mode == "agents":
                agent = agent_status(cmd, pane, claude, codex)
                if agent:
                    yield f"{pane}\t{target}\t{agent[1]}  {agent[0]}  {label}  {cwd}"
            else:
                history = tmux("capture-pane", "-pJ", "-S", "-", "-t", pane)
                for content in reversed(history.splitlines()):
                    if content.strip():
                        yield f"{pane}\t{target}\t{label}  │ {content.strip()}"
        except subprocess.CalledProcessError:
            continue  # Pane closed while the popup was open.


def main(mode):
    if not shutil.which("fzf"):
        tmux("display-message", "Install fzf to use the tmux picker")
        return
    agents = mode == "agents"
    header = "Ctrl-R 刷新 · Ctrl-P 预览" if agents else "Enter 跳转 · Ctrl-P 预览"
    if agents:
        header += " · Ctrl-W 等待 · Ctrl-U 全部"
    opts = ["fzf", "--delimiter=\t", "--with-nth=3..", "--layout=reverse",
            "--prompt=" + ("AI > " if agents else "搜索 > "), "--header=" + header,
            "--preview=tmux capture-pane -p -t {1} | tail -n 30",
            "--preview-window=down,40%,wrap" + ("" if agents else ",hidden"),
            "--bind=ctrl-p:toggle-preview"]
    if agents:
        script = shlex.quote(os.path.abspath(__file__))
        opts += [f"--bind=ctrl-r:reload(python3 {script} rows),ctrl-w:change-query(等待),ctrl-u:clear-query"]
    env = dict(os.environ, FZF_DEFAULT_OPTS="", FZF_DEFAULT_OPTS_FILE="")
    with subprocess.Popen(opts, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                          text=True, env=env) as picker:
        try:
            for row in rows(mode):
                picker.stdin.write(row + "\n")
            picker.stdin.close()
        except BrokenPipeError:
            pass
        selection = picker.stdout.readline().rstrip("\n")
        if picker.wait() or not selection:
            return
    target = selection.split("\t", 2)[1]
    tmux("switch-client", "-c", os.environ["PICKER_CLIENT"], "-t", target)


if __name__ == "__main__":
    if sys.argv[1] == "rows":
        for row in rows("agents"):
            print(row)
    else:
        main(*sys.argv[1:])
