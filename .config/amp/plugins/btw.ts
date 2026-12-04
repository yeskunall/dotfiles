import type { PluginAPI, ThreadAssistantMessage } from "@ampcode/plugin"

const MODEL = "deepseek/deepseek-v4.1-flash-1017"
const REASONING_EFFORT = "high"

export const description =
  "Adds a btw command that answers a quick side question in a separate thread without interrupting the current one."

const responseTimeoutMs = 2 * 60 * 1000

function textOf(message: ThreadAssistantMessage): string {
  return message.content
    .filter((block) => block.type === "text")
    .map((block) => block.text)
    .join("\n")
    .trim()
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
      await ctx.ui.notify("BTW sent.")

      let answer: string
      try {
        answer = textOf(await btw.waitForResponse({ timeoutMs: responseTimeoutMs })) || "(No response.)"
      } catch (error) {
        // A timed-out side thread keeps running, so stop it and say so instead of offering a dead thread.
        await btw.cancel().catch(() => {})
        await ctx.ui.notify(`The side thread was stopped: ${error instanceof Error ? error.message : String(error)}`)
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

      const url = new URL(`/threads/${btw.id}`, ctx.system.ampURL).href
      if (ctx.system.executor.kind === "local") {
        await ctx.system.open(url)
      } else {
        // Orbs and remote executors cannot open a browser on your machine.
        await ctx.ui.notify(`BTW thread: ${url}`)
      }
    },
  )
}
