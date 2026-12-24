-- Tic Tac Toe: against a friend or against the phone
local LINES = { {1,2,3}, {4,5,6}, {7,8,9}, {1,4,7}, {2,5,8}, {3,6,9}, {1,5,9}, {3,5,7} }
local X, Y, SIZE = 25, 118, 90                       -- the board: left, top, size of one field
local MODES = { "Friend", "Easy", "Hard" }
local mode = store.get("mode", 2)
local wins = store.get("wins", { x = 0, o = 0, draw = 0 })
local board, turn, over, line, thinking = {}, "x", nil, nil, false

local function winner(b)
  for _, l in ipairs(LINES) do
    if b[l[1]] and b[l[1]] == b[l[2]] and b[l[1]] == b[l[3]] then return b[l[1]], l end
  end
  for i = 1, 9 do if not b[i] then return nil end end
  return "draw"
end

-- How good is this board for "o"? Tries every way the game can go on.
local function rate(b, who, low, high, depth)
  local w = winner(b)
  if w == "o" then return 10 - depth elseif w == "x" then return depth - 10 elseif w then return 0 end
  for i = 1, 9 do
    if not b[i] then
      b[i] = who
      local r = rate(b, who == "o" and "x" or "o", low, high, depth + 1)
      b[i] = nil
      if who == "o" then low = math.max(low, r) else high = math.min(high, r) end
      if low >= high then break end
    end
  end
  return who == "o" and low or high
end

local function choose()
  local free = {}
  for i = 1, 9 do if not board[i] then free[#free + 1] = i end end
  if MODES[mode] == "Easy" and math.random() < 0.5 then return free[math.random(#free)] end
  if #free == 8 then return board[5] and 1 or 5 end  -- the first answer is always the same, no need to think
  local best, at = -99, free[1]
  for _, i in ipairs(free) do
    board[i] = "o"
    local r = rate(board, "x", -99, 99, 0)
    board[i] = nil
    if r > best then best, at = r, i end
  end
  return at
end

local function put(i)
  board[i] = turn
  local w, l = winner(board)
  if w then
    over, line = w, l
    wins[w] = wins[w] + 1
    store.set("wins", wins)
    sound.play(w == "draw" and { {330, 120}, {262, 220} } or { {523, 90}, {659, 90}, {784, 90}, {1047, 220} })
  else
    turn = turn == "x" and "o" or "x"
    sound.beep(turn == "x" and 440 or 587, 50)
    if turn == "o" and MODES[mode] ~= "Friend" then
      thinking = true
      timer.after(350, function()
        thinking = false
        if not over and turn == "o" then put(choose()) end
      end)
    end
  end
  redraw()
end

local function new()
  board, turn, over, line = {}, "x", nil, nil
  redraw()
end

function touch(kind, x, y)
  if kind ~= "down" or thinking then return end
  if over then new() return end
  local cx, cy = (x - X) // SIZE, (y - Y) // SIZE
  if cx < 0 or cx > 2 or cy < 0 or cy > 2 then return end
  local i = cy * 3 + cx + 1
  if not board[i] then put(i) end
end

local RED, BLUE = 0xF06A5A, 0x4C9BF0
function draw()
  ui.header("Tic Tac Toe")
  local text = over == "draw" and "Nobody wins. Tap to play again"
    or over and string.upper(over) .. " wins! Tap to play again"
    or thinking and "The phone is thinking" or string.upper(turn) .. " plays"
  g.text(160, 96, text, { size = 15, color = over and theme.accent or theme.dim, align = "center" })
  for i = 0, 8 do
    local x, y = X + i % 3 * SIZE, Y + i // 3 * SIZE
    g.round(x + 3, y + 3, SIZE - 6, SIZE - 6, 16, theme.card)
    local v = board[i + 1]
    if v == "x" then
      g.line(x + 27, y + 27, x + 63, y + 63, 10, RED)
      g.line(x + 63, y + 27, x + 27, y + 63, 10, RED)
    elseif v == "o" then
      g.arc(x + 45, y + 45, 22, 10, 0, 360, BLUE)
    end
  end
  if line then
    local function mid(i) return X + (i - 1) % 3 * SIZE + 45, Y + (i - 1) // 3 * SIZE + 45 end
    local x0, y0 = mid(line[1])
    local x1, y1 = mid(line[3])
    g.line(x0, y0, x1, y1, 6, theme.text)
  end
  g.text(160, 402, "X " .. wins.x .. "     Draw " .. wins.draw .. "     O " .. wins.o, { size = 15, color = theme.dim, align = "center" })
  for i, name in ipairs(MODES) do
    ui.button(14 + (i - 1) * 99, 418, 94, 38, name, function()
      mode = i
      store.set("mode", i)
      new()
    end, i == mode and "main" or "soft")
  end
end
