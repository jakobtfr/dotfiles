local P = "ctrl+a>"
local dirs = { h = "left", j = "down", k = "up", l = "right" }

-- Repeat mode: pane focus/resize without re-pressing the prefix.
rex.mode("repeat", { exclusive = true })
rex.bind(P .. "ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")

-- Pane focus: ctrl+hjkl, prefix+arrows; hjkl/arrows in repeat mode.
-- Pane resize: prefix+ctrl/alt+arrows (1%/5%); same in repeat mode.
for key, dir in pairs(dirs) do
  local focus = { direction = dir, wrap = false }
  rex.bind("ctrl+" .. key, "pane.focus", focus)
  rex.bind("repeat/" .. key, "pane.focus", focus)
  for _, prefix in ipairs { P, "repeat/" } do
    rex.bind(prefix .. dir, "pane.focus", focus)
    rex.bind(prefix .. "ctrl+" .. dir, "pane.resize", { direction = dir, amount = 1 })
    rex.bind(prefix .. "alt+" .. dir, "pane.resize", { direction = dir, amount = 5 })
  end
end

-- Prefix basics.
rex.bind(P .. "ctrl+a", "pane.send_key", { key = "ctrl+a" })
rex.bind(P .. "r", "client.config.reload")
rex.bind(P .. "b", "client.sidebar.toggle")

-- Sessions.
rex.bind(P .. "shift+n", "session.new")
rex.bind(P .. "shift+4", "session.rename")
rex.bind(P .. "s", "session.switch")
rex.bind(P .. "shift+9", "session.previous")
rex.bind(P .. "shift+0", "session.next")

-- Tabs (1-based, like tmux base-index 1).
rex.bind(P .. "c", "client.tab.new")
rex.bind(P .. "n", "client.tab.next")
rex.bind(P .. "p", "client.tab.previous")
rex.bind(P .. ",", "client.tab.rename")
rex.bind(P .. "shift+x", "client.tab.close")
rex.bind("shift+cmd+left", "client.tab.move", { direction = "backward" })
rex.bind("shift+cmd+right", "client.tab.move", { direction = "forward" })
for i = 1, 9 do
  rex.bind(P .. i, "client.tab.goto", { index = i })
end

-- Panes.
rex.bind(P .. "v", "pane.split", { direction = "right" })
rex.bind(P .. "-", "pane.split", { direction = "down" })
rex.bind(P .. "shift+h", "pane.move", { direction = "left" })
rex.bind(P .. "shift+l", "pane.move", { direction = "right" })
rex.bind(P .. "shift+1", "pane.move_to_new_tab")
rex.bind(P .. "shift+8", "pane.new_floating")
rex.bind(P .. "o", "pane.focus_next")
rex.bind(P .. "z", "pane.zoom")
rex.bind(P .. "w", "pane.go_to")

-- Close the pane, even the last one (built-in pane.close refuses that).
-- The app then removes the empty tab and session by itself.
rex.action {
  name = "close_pane",
  title = "Close Pane",
  run = function(ctx)
    if not (ctx.session_id and ctx.block_id) then return end
    local closed, err = rex.call("block.close", {
      session_id = ctx.session_id,
      block_id = ctx.block_id,
    })
    if not closed then error(err) end
  end,
}
rex.bind(P .. "x", "close_pane")
