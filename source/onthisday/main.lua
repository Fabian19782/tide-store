-- On this day: loads a few events from Wikipedia and keeps them, so it also works without Wi-Fi.
local MONTHS = { "January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December" }
local events = store.get("events", {})
local day = store.get("day", "")                     -- the day the saved events belong to, "12/24"
local shown, message, loading = 1, nil, false

local function load(today)
  loading, message = true, nil
  redraw()
  local ok, why = net.get("https://en.wikipedia.org/api/rest_v1/feed/onthisday/selected/" .. today, function(text, err)
    loading = false
    local good, data = pcall(json.decode, text or "")
    if good and data.selected and #data.selected > 0 then
      local all = data.selected
      events, day, shown = {}, today, 1
      while #events < 7 and #all > 0 do
        local e = table.remove(all, math.random(#all))
        events[#events + 1] = { year = e.year, text = e.text }
      end
      table.sort(events, function(a, b) return a.year < b.year end)
      store.set("events", events)
      store.set("day", day)
    else
      message = err or "Wikipedia sent something unexpected"
    end
    redraw()
  end)
  if not ok then loading, message = false, why end
end

function open()
  local today = sys.date("%m/%d")
  if today ~= day and not loading then load(today) end
end

function draw()
  ui.header("On this day")
  local e = events[shown]
  if e then
    local m, d = day:match("(%d+)/(%d+)")
    g.round(14, 80, 292, 316, 20, theme.card)
    g.text(34, 106, tonumber(d) .. " " .. MONTHS[tonumber(m)], { size = 15, color = theme.dim })
    g.text(34, 146, e.year < 0 and -e.year .. " BC" or tostring(e.year), { size = 40, color = theme.accent })
    g.para(34, 178, 252, e.text, { size = 18, line = 24 })
    for i = 1, #events do g.circle(160 + (i - (#events + 1) / 2) * 16, 380, 4, i == shown and theme.accent or theme.line) end
    ui.button(14, 410, 142, 44, "Back", function() shown = (shown - 2) % #events + 1 redraw() end)
    ui.button(164, 410, 142, 44, "Next", function() shown = shown % #events + 1 redraw() end, "main")
    if message or loading then g.text(302, 48, loading and "Loading" or "Not up to date", { size = 12, color = theme.dim, align = "right" }) end
  elseif loading then
    g.text(160, 230, "Asking Wikipedia", { size = 18, align = "center" })
  else
    g.para(30, 200, 260, message or "Nothing here yet", { size = 18, align = "center" })
    ui.button(60, 270, 200, 46, "Try again", function() load(sys.date("%m/%d")) end, "main")
  end
end
