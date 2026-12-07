import type { PluginAPI } from "@ampcode/plugin"

export const description =
  "Adds bro: when the user says \"bro\", Amp restates its last reply in plain language without jargon."

const INSTRUCTION = [
  "The user said \"bro\".",
  "If they are asking what you meant or saying they don't follow, restate your previous message in plain language: drop the jargon, acronyms, and code-level detail, keep the same meaning and the same decision, and be brief, like one human explaining it to another.",
  "If they are exclaiming or asking something else, respond to that instead.",
].join(" ")

export default function (amp: PluginAPI) {
  amp.on("agent.start", (event) => {
    if (!/\bbro\b/i.test(event.message)) {
      return
    }

    return { message: { content: INSTRUCTION } }
  })
}
