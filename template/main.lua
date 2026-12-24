-- A complete small app. Copy this folder, change "id" and "name" in app.json, and start here.

local n = store.get("n", 0)          -- store keeps small values, also when the phone is off. 0 = if nothing is saved yet

-- draw() puts the whole picture on the screen. It runs once, and again after redraw().
-- The screen is 320 wide and 480 high. Your part is from 74 (below the title) to 464.
function draw()
  ui.header("Counter")
  g.text(160, 190, n, { size = 60, align = "center" })

  -- a button: left, top, width, height, text, what to do, look ("main", "soft" or "bad")
  ui.button(60, 300, 200, 50, "Tap me", function()
    n = n + 1
    store.set("n", n)
    redraw()
  end, "main")

  ui.button(60, 364, 200, 44, "Start again", function()
    n = 0
    store.set("n", n)
    redraw()
  end)
end

-- These are possible too, but this app does not need them:
-- function open() end               the app comes to the front
-- function close() end              the app leaves the front
-- function tick(ms) redraw() end    again and again while it is open, for games. ms = time since the last one
-- function touch(kind, x, y) end    "down", "move", "up" or "hold", outside of buttons and lists
