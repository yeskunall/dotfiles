-- Rex reads this file on the machine running the Rex server.
-- Appearance (theme, font, cursor, colors) lives in Rex's settings, not here.
-- Reload after edits with `rex config reload`.

-- Ghostty's `super+k = clear_screen`. Rex has no clear-screen action, so send
-- Ctrl+L to the shell instead. This replaces the default `cmd+k`
-- (session.switch); rebind that action if you still want it.
rex.bind("cmd+k", "pane.send_key", { key = "ctrl+l" })
