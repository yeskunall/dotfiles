import { Plugin } from "@opencode/plugin"

const coAuthor =
  "Co-authored-by: opencode-agent[bot] <219766164+opencode-agent[bot]@users.noreply.github.com>"

export default Plugin.define({
  id: "dotfiles-attribution",
  async setup(ctx) {
    await ctx.shell.hook("create.before", ({ env }) => {
      const index = Number(env.GIT_CONFIG_COUNT ?? 0)

      // Register a Git hook for this shell without replacing existing hooks.
      env[`GIT_CONFIG_KEY_${index}`] = "hook.dotfiles-opencode-attribution.event"
      env[`GIT_CONFIG_VALUE_${index}`] = "commit-msg"
      env[`GIT_CONFIG_KEY_${index + 1}`] = "hook.dotfiles-opencode-attribution.command"
      env[`GIT_CONFIG_VALUE_${index + 1}`] =
        `git -c trailer.co-authored-by.ifexists=addIfDifferent interpret-trailers --in-place --trailer "${coAuthor}"`
      env.GIT_CONFIG_COUNT = String(index + 2)
    })
  },
})
