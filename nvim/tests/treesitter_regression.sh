#!/usr/bin/env bash
set -euo pipefail

fixture="$(mktemp "${TMPDIR:-/tmp}/nvim-treesitter-regression.XXXXXX.md")"
trap 'rm -f "$fixture"' EXIT

cat >"$fixture" <<'MARKDOWN'
# Tree-sitter regression

```lua
local value = { nested = true }
print(value)
```
MARKDOWN

output="$({
  nvim --headless "$fixture" \
    "+lua local b = vim.api.nvim_get_current_buf(); local parser = assert(vim.treesitter.get_parser(b, 'markdown')); parser:parse(true); local langs = {}; parser:for_each_tree(function(_, tree) langs[tree:lang()] = true end, true); assert(langs.markdown and langs.lua, 'markdown injection was not parsed'); Snacks.scope.get(function(scope) assert(scope, 'Snacks scope missing') end, { async = false, pos = { 4, 2 } }); assert(vim.treesitter.highlighter.active[b], 'Tree-sitter highlighter inactive'); assert(vim.bo[b].indentexpr:find('nvim%-treesitter'), 'Tree-sitter indent inactive'); assert(vim.fn.maparg('<C-Space>', 'n') ~= '', 'incremental selection mapping missing'); print('treesitter regression: ok')" \
    +qa!
} 2>&1)" || {
  printf '%s\n' "$output" >&2
  exit 1
}

printf '%s\n' "$output"
# Neovim can report a :lua assertion failure yet exit zero after +qa!.
# Require the marker printed only after every assertion succeeds.
if ! grep -q '^treesitter regression: ok' <<<"$output" ||
  grep -q "attempt to call method 'range'" <<<"$output"; then
  exit 1
fi
