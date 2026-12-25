# Pi in tmux

- `Ctrl-a f`: project/session popup; shell, Pi and Neovim retain `Ctrl-f`.
- `Ctrl-g`: jump to an agent from the bar; goes straight there if there is only one other.
- `Ctrl-a a`: running agents, questions, failures and unread results. Enter opens the agent (or its parent/result) and acknowledges the event. Escape leaves it unread.
- Cleanup: in `Ctrl-a a`, `Ctrl-x` forgets every agent whose process is gone and `Ctrl-d` forgets the selected one. From a shell: `tmux-agents prune [id]`. Pi conversation files are kept; forgotten roots just disappear from `Ctrl-a R` (use `pi --session <file>` instead).
- `Ctrl-a R`: resume a saved root Pi conversation in a new window. This does not replay the original prompt. Resume restricted children by name from their parent.
- `Ctrl-a W`: create missing `code` (Neovim), `ai` (Pi), and `serve` (shell) windows in the caller's cwd. Existing windows and focus are preserved.

The bar shows one entry per tmux session with a live agent: `○ name` while any agent there is working or waiting on you, `✓ name` once it finished and is unacknowledged; opening that session through `Ctrl-a f` (tmux-sessionizer) acknowledges it. Dead agents never appear in the bar. Closed child panes retain their saved results in the picker; ordinary child completion does not produce desktop alerts. Explicit acknowledgement avoids assuming that a focused terminal means a result has been read.

Claude Code and Codex are tracked too: their hooks (`~/.claude/settings.json`, `~/.codex/hooks.json`) call `tmux-agents hook claude|codex` on SessionStart, UserPromptSubmit, PermissionRequest, PostToolUse, Stop and SessionEnd, which writes the same records. A permission prompt or Claude's AskUserQuestion counts as blocked. `Ctrl-a R` resumes them with `claude --resume <id>` / `codex resume <id>`. Interrupting a turn with Esc fires no hook, so the bar keeps `○` until the next prompt.

OpenCode reports through the same hook from `~/.config/opencode/tui-plugins/tmux-agents`, once per window, for the chats opened in that window. `Ctrl-a R` resumes it with `opencode --session <id>`. Interrupting does clear its `○`.

Sounds (Claude Code and Codex only; Pi records bypass `hook`): the hook plays a random clip from `~/.local/share/tmux-agents/sounds/<event>/` on session start (not `/clear` or `/compact`), each prompt, a change to `done` and a change to `blocked`; repeated events in the same state stay quiet. `fetch-sounds` downloads the Warcraft III peon/peasant clips into `library/` and links defaults; `prompt/` starts empty. Pick clips by adding or removing symlinks into `library/`. `tmux-agents sound off|on|toggle` mutes all agents, `tmux-agents sound done` previews a folder, `TMUX_AGENTS_SOUND_VOLUME` (default 0.6) sets `afplay` volume.

Pi's `tmux-agent-state.ts` writes atomic local records under `~/.local/state/tmux-agents/`. Both root sessions and restricted subagents load it. `tmux-agents` reads those records, checks process identity, and resolves current panes through `@pi_agent_id`. Missing processes become interrupted, not done.

The launchd job `local.pi-tmux-notifications` checks every 15 seconds and uses Alerter for desktop notices. Notices expire after two minutes; the bar/picker remains unread until acknowledged. Delivery failures retry with a one-minute backoff; ordinary progress stays silent. Notices themselves are silent (sounds come from the hook, above) and there is no phone push. Allow Terminal/Alerter notifications in macOS if requested; a CLI success alone does not prove a banner was visible. To disable desktop notices while keeping the bar: `launchctl bootout gui/$(id -u)/local.pi-tmux-notifications`. To re-enable: `launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/local.pi-tmux-notifications.plist`.

Start new Pi instances inside tmux. Let active children finish before restarting or reloading their parent: the original extension's in-memory watcher tree is not reconstructed after restart. Saved root conversations and named child sessions remain resumable. The duplicate-writer check refuses to resume a child while its recorded process is still alive.

Resurrect/continuum still restore terminal layout; Pi resume is explicit through `Ctrl-a R`. In-flight model execution does not survive a process/server restart. Existing conversations become tracked when loaded by the new lifecycle extension; this is not a retrospective index of every old Pi transcript.

Subagents use focus-preserving right splits with no automatic layout rebalancing. Launch commands replace a dedicated placeholder; normal steering sends literal text plus Enter. Each launcher validates a pane token before reading, sending to, or closing it.

Phone access, grouped views, SSH/Tailscale configuration and push notifications remain a separate plan.
