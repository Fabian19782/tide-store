-- Shopping list: shows text input, a list and saving. Needs no permission.
local items = store.get("items", {})                 -- { {text = "Milk", done = false}, ... }

local function changed()
  store.set("items", items)
  redraw()
end

local function add()
  ui.ask("What do you need?", "", function(text)
    for name in text:gmatch("[^,]+") do              -- "milk, bread" makes two entries
      name = name:match("^%s*(.-)%s*$")
      if #name > 0 and #items < 200 then
        table.insert(items, 1, { text = name:sub(1, 1):upper() .. name:sub(2), done = false })
      end
    end
    changed()
  end)
end

local function clean()
  local left = {}
  for _, item in ipairs(items) do if not item.done then left[#left + 1] = item end end
  if #left == #items then ui.toast("Nothing is ticked off") return end
  items = left
  changed()
end

function draw()
  local rows, open = {}, 0
  for i, item in ipairs(items) do
    rows[i] = { text = item.text, check = item.done }
    if not item.done then open = open + 1 end
  end
  ui.header("Shopping list")
  g.text(302, 48, #items == 0 and "" or open == 0 and "All done" or open .. " to buy", { size = 15, color = theme.dim, align = "right" })
  ui.list(rows, function(i)
    items[i].done = not items[i].done
    changed()
  end, { bottom = 404, empty = "Your list is empty" })
  ui.button(14, 412, 142, 44, "Add", add, "main")
  ui.button(164, 412, 142, 44, "Remove done", clean)
end
