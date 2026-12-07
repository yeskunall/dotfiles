import type { PluginAPI } from "@ampcode/plugin"

export const description =
  `When the user says "bro", Amp restates its last reply in plain language without jargon.`

const INSTRUCTION = [
  "The user wrote \"bro\" somewhere in their message.",
  "If they are asking what you meant, saying they don't follow, or asking for a plainer or shorter explanation, restate your previous reply in plain language: drop the jargon, acronyms, and code-level detail, keep the same meaning and the same decision, and be brief, like one human explaining it to another.",
  "Otherwise, whether they are making a request or \"bro\" is only part of a path, identifier, quote, or code they pasted, ignore this note and answer the message itself.",
].join(" ")

export default function (amp: PluginAPI) {
  amp.on("agent.start", (event) => {
    if (!/\bbro\b/i.test(event.message)) {
      return
    }

    return { message: { content: INSTRUCTION } }
  })
}
