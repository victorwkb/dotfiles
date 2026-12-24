local p = "ctrl+a>"

rex.bind(p .. "ctrl+a", "pane.send_key", { key = "ctrl+a" })

rex.bind(p .. "c", "client.tab.new")
rex.bind(p .. "n", "client.tab.next")
rex.bind(p .. "p", "client.tab.previous")
rex.bind(p .. "shift+6", "client.navigate.back")
rex.bind(p .. ",", "client.tab.rename")
rex.bind(p .. "shift+7", "client.tab.close")
for i = 1, 9 do
  rex.bind(p .. tostring(i), "client.tab.goto", { index = i })
end

rex.bind(p .. "shift+\\", "pane.split", { direction = "right" })
rex.bind(p .. "-", "pane.split", { direction = "down" })
rex.bind(p .. "x", "pane.close")
rex.bind(p .. "m", "pane.zoom")
rex.bind(p .. "h", "pane.focus", { direction = "left" })
rex.bind(p .. "j", "pane.focus", { direction = "down" })
rex.bind(p .. "k", "pane.focus", { direction = "up" })
rex.bind(p .. "l", "pane.focus", { direction = "right" })

rex.bind(p .. "s", "session.switch")
rex.bind(p .. "shift+4", "session.rename")
rex.bind(p .. "f", "pane.go_to_directory")

rex.bind(p .. "[", "pane.copy_mode.enter")
rex.bind(p .. "r", "client.config.reload")
