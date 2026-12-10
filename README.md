# Dotfiles [![Build Status](https://github.com/anishathalye/dotfiles/workflows/CI/badge.svg)](https://github.com/anishathalye/dotfiles/actions?query=workflow%3ACI)

After cloning this repo, run `install` to automatically set up the development
environment. Note that the install script is idempotent: it can safely be run
multiple times.

The installer bootstraps the Tmux Plugin Manager (TPM). After starting tmux,
press `Ctrl-a` then `I` to install the plugins listed in `tmux/plugins.conf`.
Use `Ctrl-a` then `U` to update them. TPM manages their versions independently
of this repository.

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

Font
Hack Nerd Font Mono

License
-------

Copyright (c) 2013-2021 Anish Athalye. Released under the MIT License. See
[LICENSE.md][license] for details.

[dotfiles-local]: https://github.com/anishathalye/dotfiles-local
[dotbot]: https://github.com/anishathalye/dotbot
[license]: LICENSE.md
