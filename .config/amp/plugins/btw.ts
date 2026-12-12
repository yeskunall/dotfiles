import type {
  PluginAPI,
  PluginExecutor,
  PluginThread,
  Subscription,
  ThreadAssistantMessage,
  ThreadState,
} from "@ampcode/plugin"

const MODEL = "deepseek/deepseek-v4.1-flash-1017"
const REASONING_EFFORT = "high"

export const description =
  "Adds a btw command that answers a quick side question in a separate thread without interrupting the current one."

// waitForResponse rejects once this much time passes, even while the turn is
// still working, so the plugin follows the thread's state after that instead
// of treating the thread as finished.
const WAIT_CHUNK_MS = 10 * 60 * 1000

function textOf(message: ThreadAssistantMessage): string {
  return message.content
    .filter((block) => block.type === "text")
    .map((block) => block.text)
    .join("\n")
    .trim()
}

/** Resolve with the state the thread settles in, without ever stopping it. */
function waitUntilSettled(thread: PluginThread): Promise<ThreadState> {
  return new Promise((resolve, reject) => {
    let subscription: Subscription | undefined
    let settled = false
    const finish = (state: ThreadState) => {
      if (settled) return
      settled = true
      subscription?.unsubscribe()
      resolve(state)
    }
    const fail = (error: unknown) => {
      if (settled) return
      settled = true
      subscription?.unsubscribe()
      reject(error)
    }

    // Subscribe before reading the current state so a turn that finishes in
    // between still reaches us. A cached state may replay during subscribe, so
    // release the subscription that arrives after that replay.
    subscription = thread.state.subscribe({
      next: (state) => {
        if (state === "idle" || state === "error") finish(state)
      },
      error: fail,
    })
    if (settled) subscription.unsubscribe()

    void thread.state.get().then((state) => {
      if (state === "idle" || state === "error") finish(state)
    }, fail)
  })
}

async function lastReply(thread: PluginThread): Promise<ThreadAssistantMessage | undefined> {
  const reply = (await thread.messages({ roles: ["assistant"], limit: 1 })).at(-1)
  return reply?.role === "assistant" ? reply : undefined
}

/**
 * A side thread keeps working until it answers, so a wait that expires mid-turn
 * is followed by the thread's state instead of cancelling the thread.
 */
async function waitForAnswer(
  thread: PluginThread,
  executor: PluginExecutor,
): Promise<ThreadAssistantMessage> {
  let expired: unknown
  try {
    return await thread.waitForResponse({ timeoutMs: WAIT_CHUNK_MS })
  } catch (error) {
    expired = error
  }

  // waitForResponse keeps a remote executor awake while it waits, so the wait
  // that replaces it has to hold that lease itself.
  const lease =
    executor.kind === "local" ? undefined : await executor.keepAlive().catch(() => undefined)
  try {
    if ((await waitUntilSettled(thread)) === "idle") {
      const reply = await lastReply(thread)
      if (reply) return reply
    }
  } finally {
    lease?.unsubscribe()
  }
  throw expired
}

export default function (amp: PluginAPI) {
  const btwAgent = amp.createAgent({ model: MODEL, reasoningEffort: REASONING_EFFORT })

  amp.registerCommand(
    "btw.ask",
    {
      title: "Ask",
      category: "btw",
      description: "Ask a quick side question in a separate thread",
    },
    async (ctx) => {
      const question = await ctx.ui.input({
        title: "BTW",
        helpText: "Ask a quick side question without interrupting this thread.",
        submitButtonText: "Send",
      })
      if (!question?.trim()) {
        return
      }

      // Keep the side thread linked to this one, but do not switch to it.
      const btw = await btwAgent.createThread(ctx.thread ? { parentThreadID: ctx.thread.id } : {})
      await btw.appendUserMessage({
        type: "user-message",
        content: `Answer in a few sentences: ${question.trim()}`,
      })
      const url = new URL(`/threads/${btw.id}`, ctx.system.ampURL).href
      await ctx.ui.notify(`BTW sent: ${url}`)

      let answer: string
      try {
        answer = textOf(await waitForAnswer(btw, ctx.system.executor)) || "(No response.)"
      } catch (error) {
        // The thread is still there and may have more to say, so link it
        // instead of stopping it.
        await ctx.ui.notify(
          `The side thread did not answer: ${error instanceof Error ? error.message : String(error)}\n${url}`,
        )
        return
      }

      const open = await ctx.ui.confirm({
        title: "BTW Response",
        message: answer,
        confirmButtonText: "Open BTW Thread",
      })
      if (!open) {
        return
      }

      if (ctx.system.executor.kind === "local") {
        await ctx.system.open(url)
      } else {
        // Orbs and remote executors cannot open a browser on your machine.
        await ctx.ui.notify(`BTW thread: ${url}`)
      }
    },
  )
}
