export NVM_DIR="$HOME/.config/nvm"

# Use the default node right away and load nvm itself on first use
_nvm_load() {
  unfunction nvm _nvm_load 2>/dev/null
  \. "$NVM_DIR/nvm.sh"
  \. "$NVM_DIR/bash_completion"
}
nvm() { _nvm_load; nvm "$@" }

_node_bin="$NVM_DIR/versions/node/v$(<"$NVM_DIR/alias/default")/bin"
if [ -d "$_node_bin" ]; then export PATH="$_node_bin:$PATH"; else _nvm_load; fi
unset _node_bin
