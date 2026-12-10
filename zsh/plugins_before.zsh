# External plugins (initialized before)

# Load completions before compinit in settings.zsh.
if [[ -r ~/.zsh/.antidote/antidote.zsh ]]; then
    source ~/.zsh/.antidote/antidote.zsh
    antidote load ~/.zsh/plugins-before.txt ~/.zsh/.antidote-cache/plugins-before.zsh
else
    print -u2 'antidote is missing; run the dotfiles install script.'
fi
# Spaceship prompt
# fpath=("${HOME}/.zfunctions" $fpath)
