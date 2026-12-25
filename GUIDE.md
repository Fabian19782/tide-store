# How to write an app for Tide OS

An app is a small program in **Lua 5.4**. It runs on its own in a safe box: it can only use what is written here.
You need a text editor, Python 3 on your PC, and the phone on the USB cable. You do not need the big build.

## 1. The first app in five minutes

1. Copy the folder `template` and give it a new name.
2. Open `app.json` and change `id` (small letters and digits, never used before), `name` and `author`.
3. Try it on the phone: `python tools/try.py my-app`. The app is installed and starts. Everything you `print()` appears on the PC.
4. Change `main.lua`, run the same command again.
5. Pack it for others: `python tools/pack.py my-app` makes `ID.tapp`. Send that file to the phone with **Settings > Receive files**.

## 2. The files

| File | What |
|---|---|
| `app.json` | name, version, permissions |
| `main.lua` | the program |
| `icon.png` | 56 x 56 pixels, the phone cuts the corners. Without it you get a coloured tile with a letter |
| others | your own pictures, texts, or Lua files for `require("name")`. No folders |

`app.json`: `code` is a number that must grow with every version. `memory` is in KB (64 to 2048). `full: true` hides the status bar.
`permissions` can hold `internet`, `sound`, `notifications`, `pictures`, `microphone`. For `internet` you also name the addresses in `hosts`. The user sees all this before installing.

## 3. How an app works

The phone calls these functions, if you write them:

| Function | When |
|---|---|
| `draw()` | puts the whole picture on the screen. Runs at the start and after every `redraw()` |
| `open()` / `close()` | the app comes to the front / leaves it |
| `tick(ms)` | again and again while it is open, 30 times per second (`sys.rate(60)` for more). `ms` = time since the last one |
| `touch(kind, x, y)` | finger outside of buttons and lists. `kind` is `"down"`, `"move"`, `"up"` or `"hold"` |

The screen is **320 wide and 480 high**. Your part is from y = 74 (below the title) to y = 464.
`draw()` only describes the picture. Change your variables somewhere else, then call `redraw()`.

## 4. All functions

**Drawing** (only inside `draw()`). Colours are numbers like `0xFF8800`. `theme` has the colours of the phone: `bg, card, card2, text, dim, line, accent, onaccent, good, bad`.

```lua
g.clear(color)                              g.rect(x, y, w, h, color, alpha)          -- alpha 0..1
g.round(x, y, w, h, radius, color, alpha)   g.frame(x, y, w, h, radius, thick, color)
g.circle(x, y, radius, color, alpha)        g.arc(x, y, radius, thick, from, to, color)  -- degrees, 0 = top
g.line(x0, y0, x1, y1, thick, color)        g.image(picture, x, y, w, h, radius)
g.text(x, y, text, {size=, color=, align=, bold=, max=})     -- one line, y is its middle
g.para(x, y, width, text, {size=, color=, align=, line=})    -- several lines, gives back the height
g.width(text, {size=})                                       -- how wide it would be
```

Sizes of letters: 12, 15, 18, 22, 30, and for numbers 44 and 84. `align` is `"left"`, `"center"` or `"right"`.

**Controls** (only inside `draw()`)

```lua
ui.header(title)
ui.button(x, y, w, h, text, fn, look)       -- look: "main", "soft" or "bad"
ui.toggle(x, y, on, fn)                     -- fn(new_value), y is the middle
ui.slider(x, y, w, value, fn)               -- value and fn(value) are 0..1
ui.list(items, fn, {top=, bottom=, empty=}) -- fn(number). An item is a text or {text=, right=, check=true/false}
```

**Anywhere**

```lua
ui.ask(title, text, fn)          -- lets the user type, then fn(text)
ui.toast(text)                   -- a short message
store.get(name, default)         store.set(name, value)      -- small values and tables, saved by themselves
file.read(name)   file.write(name, text)   file.remove(name)   file.list()    -- up to 1 MB in all
timer.after(ms, fn)   timer.every(ms, fn)   timer.stop(number)                 -- run while the app is open
sys.time()   sys.date("%d.%m.%Y %H:%M")   sys.millis()   sys.battery()   sys.rate(n)
json.encode(value)   json.decode(text)   image("picture.png")   require("name")   print(...)
```

**With permission**

```lua
sound.beep(hz, ms)                          sound.play({{hz, ms}, {hz, ms}})
net.get("https://...", function(text, err) end)              -- only https, only your hosts, up to 256 KB
notify(title, text)                         mic.level()      -- 0..100
pictures.list()                             pictures.load(name, w, h)
```

From Lua itself: `math`, `string`, `table`, `utf8`, `coroutine`, `pcall`, `pairs` and so on. There is no `io`, `os`, `debug` or `package`.

## 5. Rules of the box

- A function that needs more than 3 seconds is stopped, and the phone shows "has stopped" with the line of the error.
- At most 4,000 drawing commands per picture, 16 timers, 64 files.
- If something can go wrong, a function gives back `nil` and a text that says why.
- An app never sees other apps, your notes, passwords or keys.

## 6. Into the store

The list of the store is signed with a key that only the owner has. So you cannot upload an app yourself: open an issue or a pull request with your folder.

## Themes

A theme (Tide OS 2.1 and newer) is a package without a program: only `app.json` and `icon.png`. In `app.json`, `"type"` is `"theme"` and there is one more part:

```json
"theme": {
  "light": { "bg": "#EDF8F4", "card": "#FFFFFF", "card2": "#D6EEE5", "text": "#10302A", "dim": "#48695F", "line": "#B5D8CC", "accent": "#0E7F66" },
  "dark":  { "bg": "#09140F", "card": "#13231D", "card2": "#20362E", "text": "#E9F8F2", "dim": "#92B5A8", "line": "#34504A", "accent": "#6FE3BE" },
  "shape": "soft", "wallpaper": "Glacier", "sound": "beep", "tap": 1900, "good": [[1175, 60], [1568, 110]], "bad": [[494, 90], [392, 160]]
}
```

- `shape`: `soft`, `round`, `square` or `leaf`. `wallpaper`: Tide, Dune, Pine, Night, Dawn, Aurora, Glacier, Ember or Living.
- `sound`: `piano`, `organ`, `synth` or `beep`. `tap` is the height of the key sound in Hz. `good` and `bad`: one to four tones, each with Hz and milliseconds.
- `text` must stand out from `bg`, `card` and `card2`, and `dim` from `bg` and `card`, by at least 4.5 to 1. `pack.py` and the phone check this and refuse the theme otherwise.
