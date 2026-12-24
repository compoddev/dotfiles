// Plays the same Warcraft III clips as the Claude Code hook (~/.local/scripts/tmux-agents):
// a random file from ~/.local/share/tmux-agents/sounds/<event>/, silent when the folder is empty.
// Inside tmux the tmux-agents plugin reports to that hook, which plays them, so this one stays quiet.
// `tmux-agents sound on|off` mutes both. Keep `attention.sound` off in cli.json or sounds double up.
import { spawn } from "node:child_process"
import { existsSync, mkdirSync, readdirSync, writeFileSync } from "node:fs"
import { homedir, tmpdir } from "node:os"
import path from "node:path"
import { Plugin } from "@opencode/plugin/tui"

const SOUNDS = path.join(homedir(), ".local/share/tmux-agents/sounds")
const MUTED = path.join(homedir(), ".local/state/tmux-agents/muted")
const CLAIMS = path.join(tmpdir(), "opencode-warcraft-sounds")
const VOLUME = "0.6"

// Every open TUI receives every session's events; the first to create the file plays the sound.
function claim(eventID: string) {
  try {
    mkdirSync(CLAIMS, { recursive: true })
    writeFileSync(path.join(CLAIMS, eventID), "", { flag: "wx" })
    return true
  } catch {
    return false
  }
}

function play(event: "start" | "prompt" | "done" | "blocked", eventID?: string) {
  const folder = path.join(SOUNDS, event)
  if (existsSync(MUTED) || !existsSync(folder)) return
  const clips = readdirSync(folder).filter((name) => /\.(wav|mp3|aiff|m4a)$/i.test(name))
  if (!clips.length || (eventID && !claim(eventID))) return
  const clip = path.join(folder, clips[Math.floor(Math.random() * clips.length)])
  spawn("afplay", ["-v", VOLUME, clip], { stdio: "ignore", detached: true })
    .on("error", () => {})
    .unref()
}

export default Plugin.define({
  id: "local.warcraft-sounds",
  setup(context) {
    if (process.env.TMUX && process.env.TMUX_PANE) return
    const { data } = context
    const waiting = new Map<string, ReturnType<typeof setTimeout>>()
    let lastBlocked = 0

    // Subagents stay quiet unless they need input.
    const isRoot = async (sessionID: string) => {
      if (!data.session.get(sessionID)) await data.session.sync(sessionID).catch(() => {})
      return !data.session.get(sessionID)?.parentID
    }
    // A running subagent wakes its parent again, so the parent isn't done yet.
    const hasRunningChild = (sessionID: string) =>
      data.session
        .family(sessionID)
        .some((id) => data.session.get(id)?.parentID === sessionID && data.session.status(id) === "running")

    // Wait briefly so auto-accepted permissions stay silent; several requests at once play one sound.
    const blocked = (requestID: string, eventID: string) => {
      if (waiting.has(requestID)) return
      waiting.set(
        requestID,
        setTimeout(() => {
          if (Date.now() - lastBlocked < 2000) return
          lastBlocked = Date.now()
          play("blocked", eventID)
        }, 500),
      )
    }
    const answered = (requestID: string) => {
      clearTimeout(waiting.get(requestID))
      waiting.delete(requestID)
    }

    // Memory storage survives plugin reloads, so this plays once per launch.
    const [state, update] = context.storage.memory("state", { initial: { started: false } })
    if (!state.started) {
      update((draft) => {
        draft.started = true
      })
      play("start")
    }

    const stops = [
      data.on("session.inbox.enqueued", async (event) => {
        if (event.data.item.type === "user" && (await isRoot(event.data.sessionID))) play("prompt", event.id)
      }),
      data.on("session.execution.succeeded", async (event) => {
        if (hasRunningChild(event.data.sessionID)) return
        if (await isRoot(event.data.sessionID)) play("done", event.id)
      }),
      data.on("permission.asked", (event) => blocked(event.data.id, event.id)),
      data.on("permission.replied", (event) => answered(event.data.requestID)),
      data.on("form.created", (event) => blocked(event.data.form.id, event.id)),
      data.on("form.replied", (event) => answered(event.data.id)),
      data.on("form.cancelled", (event) => answered(event.data.id)),
    ]
    return () => {
      stops.forEach((stop) => stop())
      waiting.forEach((timer) => clearTimeout(timer))
    }
  },
})
