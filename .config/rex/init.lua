-- Rex reads this file on the machine running the Rex server.
-- Appearance (theme, font, cursor, colors) lives in Rex's settings, not here.
-- Reload after edits with `rex config reload`.

-- Ghostty's `super+k = clear_screen`, but Rex keeps `cmd+k` for its session
-- switcher. `shift+cmd+k` drops the screen and scrollback and puts the current
-- line at the top; it does nothing while a full-screen program is running.
rex.bind("shift+cmd+k", "com.superlogical.terminal.clear")
