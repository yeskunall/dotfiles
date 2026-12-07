-- Rex reads this file on the machine running the Rex server.
-- Appearance (theme, font, cursor, colors) lives in Rex's settings, not here.
-- Reload after edits with `rex config reload`.

-- Ghostty's `super+k = clear_screen`. Rex's `clear` method clears the screen
-- and scrollback while keeping the current line. This replaces the default
-- `cmd+k` (session.switch); rebind that action if you still want it.
rex.bind("cmd+k", function()
  rex.block.call("com.superlogical.terminal", "clear", {})
  return true
end)
