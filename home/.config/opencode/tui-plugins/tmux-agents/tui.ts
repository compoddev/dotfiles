// Reports this OpenCode window to ~/.local/scripts/tmux-agents, using the same hook
// events as Claude Code and Codex, so it shows in the tmux bar, picker and notifications.
import { spawn, spawnSync } from "node:child_process"
import { homedir } from "node:os"
import path from "node:path"
import { Plugin } from "@opencode/plugin/tui"

const SCRIPT = path.join(homedir(), ".local/scripts/tmux-agents")
const sleep = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms))

export default Plugin.define({
  id: "local.tmux-agents",
  setup(context) {
    if (!process.env.TMUX || !process.env.TMUX_PANE) return
    const { data } = context
    const owned = new Set<string>() // root sessions opened in this window
    const waiting = new Map<string, ReturnType<typeof setTimeout>>()
    let reported: string | undefined
    let queue = Promise.resolve()

    const payload = (event: string, extra: object = {}) =>
      JSON.stringify({
        hook_event_name: event,
        session_id: reported,
        transcript_path: reported && `opencode:${reported}`,
        cwd: context.location?.directory ?? process.cwd(),
        ...extra,
      })
    // One at a time, so states arrive in order.
    const send = (event: string, extra?: object) => {
      const input = payload(event, extra)
      queue = queue.then(
        () =>
          new Promise<void>((resolve) => {
            const child = spawn(SCRIPT, ["hook", "opencode"], { stdio: ["pipe", "ignore", "ignore"], timeout: 5000 })
            child.on("error", () => resolve())
            child.on("close", () => resolve())
            child.stdin.on("error", () => {})
            child.stdin.end(input)
          }),
      )
    }

    const rootOf = async (sessionID: string) => {
      if (!data.session.get(sessionID)) await data.session.sync(sessionID).catch(() => {})
      return data.session.root(sessionID) ?? sessionID
    }
    const visible = async () => {
      const route = context.ui.router.current()
      if (route.type !== "session") return
      const root = await rootOf(route.sessionID)
      owned.add(root)
      return root
    }
    // The server sends every session's events to every window; keep only this window's.
    const isOwned = async (root: string) => {
      await visible()
      return owned.has(root)
    }
    const report = (root: string, event: string, extra?: object) => {
      if (reported !== root) {
        reported = root
        send("SessionStart", { source: "switch" })
      }
      send(event, extra)
    }
    const busy = (except?: string) =>
      [...owned].some((root) =>
        [root, ...data.session.family(root)].some((id) => id !== except && data.session.status(id) === "running"),
      )

    const started = async (sessionID: string) => {
      const root = await rootOf(sessionID)
      if (root !== sessionID) return
      // A new chat starts running just before the window switches to it.
      for (let i = 0; i < 10 && !(await isOwned(root)); i++) await sleep(200)
      if (owned.has(root) && data.session.status(root) === "running") report(root, "UserPromptSubmit")
    }
    const stopped = async (sessionID: string, event: string, extra?: object) => {
      const root = await rootOf(sessionID)
      if (root !== sessionID || !(await isOwned(root)) || busy(root)) return
      report(root, event, extra)
    }
    // Wait briefly so auto-accepted permissions don't count as blocked.
    const blocked = async (requestID: string, sessionID: string) => {
      waiting.set(
        requestID,
        setTimeout(async () => {
          const root = await rootOf(sessionID)
          if ((await isOwned(root)) && waiting.has(requestID)) report(root, "PermissionRequest")
        }, 500),
      )
    }
    const answered = (requestID: string) => {
      clearTimeout(waiting.get(requestID))
      if (waiting.delete(requestID) && !waiting.size && reported) send("PostToolUse")
    }

    const [state, update] = context.storage.memory("state", { initial: { started: false } })
    const first = !state.started
    if (first) update((draft) => void (draft.started = true))
    void visible().then((root) => {
      reported = root
      send("SessionStart", { source: first ? "startup" : "reload" })
      if (root && data.session.status(root) === "running") send("UserPromptSubmit")
    })

    const stops = [
      data.on("session.execution.started", (event) => started(event.data.sessionID)),
      data.on("session.execution.succeeded", (event) => stopped(event.data.sessionID, "Stop")),
      data.on("session.execution.failed", (event) => stopped(event.data.sessionID, "StopFailure")),
      data.on("session.execution.interrupted", (event) => stopped(event.data.sessionID, "SessionEnd", { reason: "clear" })),
      data.on("permission.asked", (event) => blocked(event.data.id, event.data.sessionID)),
      data.on("permission.replied", (event) => answered(event.data.requestID)),
      data.on("form.created", (event) => blocked(event.data.form.id, event.data.form.sessionID)),
      data.on("form.replied", (event) => answered(event.data.id)),
      data.on("form.cancelled", (event) => answered(event.data.id)),
    ]
    return () => {
      stops.forEach((stop) => stop())
      waiting.forEach((timer) => clearTimeout(timer))
      // Must finish before OpenCode exits. After a plugin reload, setup reopens the record.
      spawnSync(SCRIPT, ["hook", "opencode"], { input: payload("SessionEnd"), timeout: 2000 })
    }
  },
})
