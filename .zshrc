export XDG_CONFIG_HOME="$HOME/.config"

# SSH - Disabled for now
# source $HOME/.config/shell/sshEval.sh

# Preferred editor for local and remote sessions
if [[ -n $SSH_CONNECTION ]]; then
  export EDITOR='vim'
else
  export EDITOR='nvim'
fi

# ---- Atuin ------
export ATUIN_NOBIND="true"

source $XDG_CONFIG_HOME/shell/brew.sh
source $XDG_CONFIG_HOME/shell/zinit.sh
source $XDG_CONFIG_HOME/shell/nvm.sh
source $XDG_CONFIG_HOME/shell/history.sh
source $XDG_CONFIG_HOME/shell/fzf.sh
source $XDG_CONFIG_HOME/shell/yazi.sh
source $XDG_CONFIG_HOME/shell/completionStyling.sh
source $XDG_CONFIG_HOME/shell/aliases.sh


# ---- Bat ----
export BAT_THEME="tokyonight_night"
export ATAC_THEME="$XDG_CONFIG_HOME/atac/tokyonight.toml"


. "$HOME/.cargo/env" 

eval "$(oh-my-posh init zsh --config $XDG_CONFIG_HOME/oh-my-posh/zen.toml)"

export PATH=$PATH:/Users/aivanov/.spicetify
export PATH=$PATH:"$HOME/.local/scripts/"
export PATH="$HOME/go/bin:$PATH"

bindkey -s ^f "tmux-sessionizer\n"

# export PNPM_HOME="$HOME/Library/pnpm"
# export PATH="$PNPM_HOME:$PATH"
# pnpm
export PNPM_HOME="/Users/aivanov/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end
