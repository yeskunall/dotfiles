-- Rex reads this file on the machine running the Rex server.
-- Appearance (theme, font, cursor, colors) lives in Rex's settings, not here.
-- Reload after edits with `rex config reload`.

-- Ghostty's `super+k = clear_screen`. The terminal's `clear` method drops the
-- screen and scrollback and puts the current line at the top; it does nothing
-- while a full-screen program is running. This replaces the default `cmd+k`
-- (session.switch); rebind that action if you still want it.
rex.bind("cmd+k", "com.superlogical.terminal.clear")
