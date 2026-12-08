alias ll="ls -al"
alias ta="tmux attach"
alias vim="nvim"
alias ta='tmux attach -t'
alias tn='tmux new -s'
alias treeg='tree --gitignore'
alias treed='tree -d --gitignore'

export EDITOR=vim

#gpg
export GPG_TTY=$(tty)

# work
ulimit -n 4096

# typescript
export NPM_PACKAGES="$HOME/.npm-packages"
export PATH=$HOME/bin:$HOME/.local/bin:$PATH
export PATH="$NPM_PACKAGES/bin:$PATH"
unset MANPATH
export MANPATH="$NPM_PACKAGES/share/man:$(manpath)"
export NODE_PATH="$NPM_PACKAGES/lib/node_modules:$NODE_PATH"

if [ -f ~/.cargo/env ]; then
    . "$HOME/.cargo/env"
fi

if command -v direnv >/dev/null 2>&1; then
    eval "$(direnv hook zsh)"
fi
bindkey -e

# brew-installed python
export PATH="/usr/local/opt/python/libexec/bin:$PATH"
# brew-installed git, etc.
export PATH="/usr/local/bin:$PATH"

# wezterm on mac with tmux seemed to need this?
stty icrnl
export PATH="/opt/homebrew/opt/openjdk@17/bin:$PATH"
export PATH="/opt/homebrew/bin:$PATH"
export PATH="/opt/homebrew/sbin:$PATH"
export GPG_TTY="$(tty)"
export SSH_AUTH_SOCK=$(gpgconf --list-dirs agent-ssh-socket)
gpgconf --launch gpg-agent

# opencode
export GITHUB_MCP_PAT=$(cat ~/.config/github_mcp_pat.txt)
