setopt promptsubst

# Load completion functions
fpath=(~/.zsh/completion /opt/homebrew/share/zsh/site-functions /usr/local/share/zsh/site-functions $fpath)

# Completion
autoload -U compinit
# Skip the security check when the dump file is fresh (less than 20 hours old)
if [ -f ~/.zcompdump ] && [ "$(find ~/.zcompdump -mmin -1200 2>/dev/null)" ]; then
  compinit -C -u
else
  compinit -u
fi

# Load custom executable functions
for function in ~/.zsh/functions/*; do
  source "$function"
done

# Colors
autoload -U colors
colors
export CLICOLOR=1

# History
setopt hist_ignore_all_dups inc_append_history
HISTFILE=~/.zhistory
HISTSIZE=50000
SAVEHIST=50000

# Directory navigation
setopt autocd autopushd pushdminus pushdsilent pushdtohome cdablevars
DIRSTACKSIZE=5

# Extended globbing
setopt extendedglob

# Allow [ or ] wherever you want
unsetopt nomatch

# Vi mode
bindkey -v
bindkey "^F" vi-cmd-mode
bindkey -M viins jj vi-cmd-mode

# Keybindings
bindkey "^A" beginning-of-line
bindkey "^E" end-of-line
bindkey "^K" kill-line
bindkey "^R" history-incremental-search-backward
bindkey "^P" history-search-backward
bindkey "^Y" accept-and-hold
bindkey "^N" insert-last-word
bindkey -s "^T" "^[Isudo ^[A" # "t" for "toughguy"

set -o nobeep

# Aliases
[[ -f ~/.aliases ]] && source ~/.aliases

# Zsh syntax highlighting (Homebrew)
if [ -f /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]; then
  source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
elif [ -f /usr/local/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]; then
  source /usr/local/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
elif [ -f /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]; then
  source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
elif [ -f ~/.zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]; then
  source ~/.zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi

# Local config
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

# Secrets
[[ -f ~/.secrets ]] && source ~/.secrets

setopt interactivecomments

# NVM (lazy-loaded on first use to keep shell startup fast)
export NVM_DIR="$HOME/.nvm"
# The helper name must not start with "_": tools that snapshot shell functions
# (e.g. Claude Code) skip underscore-prefixed ones as completion functions, which
# would leave the wrappers below calling a missing helper.
# The wrappers use `command` so they can never recurse into themselves.
nvm_lazy_load() {
  unset -f nvm node npm npx pnpm nvm_lazy_load
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
  [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
}
nvm() { nvm_lazy_load; nvm "$@"; }
node() { nvm_lazy_load; command node "$@"; }
npm() { nvm_lazy_load; command npm "$@"; }
npx() { nvm_lazy_load; command npx "$@"; }
pnpm() { nvm_lazy_load; command pnpm "$@"; }

# bun completions
export BUN_INSTALL="$HOME/.bun"
[ -s "$BUN_INSTALL/_bun" ] && source "$BUN_INSTALL/_bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# RVM must run after other PATH changes so its selected Ruby stays active.
if [[ -s "$HOME/.rvm/scripts/rvm" ]]; then
  source "$HOME/.rvm/scripts/rvm"
fi

# Starship prompt (must be last)
eval "$(starship init zsh)"
