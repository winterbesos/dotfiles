# External plugins (initialized before)

# Bootstrap antidote on machines that have pulled the configuration but have
# not run the installer yet. Clone into a temporary directory to avoid leaving
# a partial installation after a network failure.
if [[ ! -e ~/.zsh/.antidote ]] && (( $+commands[git] )); then
    local antidote_tmp
    antidote_tmp=$(mktemp -d ~/.zsh/.antidote-install.XXXXXXXX) || antidote_tmp=''
    if [[ -n "$antidote_tmp" ]]; then
        if git clone --quiet --depth=1 https://github.com/mattmc3/antidote.git "$antidote_tmp/repo" &&
           [[ ! -e ~/.zsh/.antidote ]]; then
            mv "$antidote_tmp/repo" ~/.zsh/.antidote
        fi
        command rm -rf -- "$antidote_tmp"
    fi
    unset antidote_tmp
fi

# Load completions before compinit in settings.zsh.
if [[ -r ~/.zsh/.antidote/antidote.zsh ]]; then
    source ~/.zsh/.antidote/antidote.zsh
    antidote load ~/.zsh/plugins-before.txt ~/.zsh/.antidote-cache/plugins-before.zsh
else
    print -u2 'antidote is missing; run the dotfiles install script.'
fi
# Spaceship prompt
# fpath=("${HOME}/.zfunctions" $fpath)
