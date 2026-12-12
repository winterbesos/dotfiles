# Dotfiles [![Build Status](https://github.com/anishathalye/dotfiles/workflows/CI/badge.svg)](https://github.com/anishathalye/dotfiles/actions?query=workflow%3ACI)

After cloning this repo, run `install` to automatically set up the development
environment. Note that the install script is idempotent: it can safely be run
multiple times.

The installer bootstraps the Tmux Plugin Manager (TPM). After starting tmux,
press `Ctrl-a` then `I` to install the plugins listed in `tmux/plugins.conf`.
Use `Ctrl-a` then `U` to update them. TPM manages their versions independently
of this repository.

For a compact tmux layout on a phone in portrait orientation, run:

```sh
tmux -L mobile -f ~/.config/tmux/mobile.conf new-session -A -s mobile
```

This uses a separate tmux server with the regular powerline bar, omitting only
IP addresses, the right-side path, and date/time. Both `Ctrl-a` and `F1` work as
the prefix; press `F1` twice to send a literal `F1`. Use prefix then `r` to reload
the mobile configuration.

In either configuration, press prefix then `M` (Shift-m) to toggle the mobile
status bar. CPU/memory and other segments remain visible; IP addresses, the
right-side path, and date/time are hidden. The toggle applies to all sessions on
the current tmux server and survives reloading the main configuration.

Both layouts support these prefix shortcuts. The two pickers use Python 3
and fzf. Press Enter to switch to a pane, Ctrl-P to toggle its live screen
preview, or Esc to close the picker.

* `/` searches the scrollback of every pane on this server. Selecting a
  match opens its pane at the current screen.
* `D` lists foreground Codex and Claude Code clients. Ctrl-R refreshes,
  Ctrl-W searches for waiting tasks, and Ctrl-U clears the query.
* `Z` hides the session status bar and zooms the current pane. Press it
  again to restore the original window and session settings.

The key inspector and client chooser moved to prefix then `Alt-/` and
`Alt-Shift-d`. The AI picker reads pane options `@claude_state` and
`@codex_state`. Without those, it labels screen estimates or shows unknown.
For Codex, register `python3 ~/.config/tmux/codex-state.py` as a command
hook for the events in the script's `STATES` map in `~/.codex/hooks.json`.
Review the hooks in Codex with `/hooks`.

Zsh plugins are managed by [antidote](https://github.com/mattmc3/antidote),
which the installer or the first zsh startup bootstraps. The plugin lists are `zsh/plugins-before.txt`
and `zsh/plugins-after.txt`; run `antidote update` in zsh to update them.

Run `task` to list dotfiles tasks and `task check` to check shell syntax and
Git diff whitespace. In a project with a Taskfile, `tl` lists its tasks; `ld`
opens lazydocker for the current Docker context.

For the color scheme to look right, you will also need terminal-specific
support. The configuration for that, along with a whole bunch of other
machine-specific configuration, is located in [dotfiles-local][dotfiles-local].

Dotfiles uses [Dotbot][dotbot] for installation.

Making Local Customizations
---------------------------

You can make local customizations for some programs by editing these files:

* `vim` : `~/.vimrc_local`
* `emacs` : `~/.emacs_local`
* `zsh` / `bash` : `~/.shell_local_before` run first
* `zsh` : `~/.zshrc_local_before` run before `.zshrc`
* `zsh` : `~/.zshrc_local_after` run after `.zshrc`
* `zsh` / `bash` : `~/.shell_local_after` run last
* `git` : `~/.gitconfig_local`
* `hg` : `~/.hgrc_local`
* `tmux` : `~/.tmux_local.conf`
* `mycli` : `~/.myclirc.local` (private DSN aliases only)

Mycli's shared settings and colors are managed in `myclirc`, linked to
`~/.myclirc`. It loads private connections from `~/.myclirc.local` through
`main.shared_dsns_file`. Keep that local file outside the repository, with
permissions `600`, and put connection aliases in its `[alias_dsn]` section.
Other settings in the local file are not loaded by this mechanism.

Font
Hack Nerd Font Mono

License
-------

Copyright (c) 2013-2021 Anish Athalye. Released under the MIT License. See
[LICENSE.md][license] for details.

[dotfiles-local]: https://github.com/anishathalye/dotfiles-local
[dotbot]: https://github.com/anishathalye/dotbot
[license]: LICENSE.md
