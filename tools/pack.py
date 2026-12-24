"""pack.py FOLDER... [--out DIR]: checks an app and packs it as ID.tapp. Needs only Python. The phone checks everything again."""
import json, os, re, struct, sys, zipfile
PERMS = ["internet", "sound", "notifications", "pictures", "microphone"]
def check(folder):                                   # returns app.json, or stops with a text that says what is wrong
    def bad(t): raise SystemExit(f"{folder}: {t}")
    try: j = json.load(open(os.path.join(folder, "app.json"), encoding="utf-8"))
    except Exception as e: bad(f"app.json cannot be read: {e}")
    if not re.fullmatch(r"[a-z0-9]{2,24}", str(j.get("id", ""))) or j["id"] in ("test", "list", "busy"): bad("id: 2 to 24 small letters and digits")
    if not 1 <= len(str(j.get("name", "")).encode()) <= 23: bad("name: 1 to 23 characters")
    if not re.fullmatch(r"[0-9.]{1,11}", str(j.get("version", ""))): bad('version: for example "1.0"')
    if not isinstance(j.get("code"), int) or j["code"] < 1: bad("code: a number that grows with every version, starts at 1")
    if len(j.get("text", "").encode()) > 399: bad("text: 399 characters at most")
    if j.get("type", "app") != "app" or j.get("api", 1) != 1: bad("type must be app, api must be 1")
    for p in j.get("permissions", []):
        if p not in PERMS: bad(f"unknown permission {p}. Possible: {', '.join(PERMS)}")
    h = j.get("hosts", [])
    if bool(h) != ("internet" in j.get("permissions", [])): bad('the permission "internet" and "hosts" belong together')
    if len(h) > 8 or any(not re.fullmatch(r"[a-z0-9-]+(\.[a-z0-9-]+)+", x) for x in h): bad('hosts: up to 8 names like "en.wikipedia.org", without https://')
    if not 64 <= j.get("memory", 512) <= 2048: bad("memory: 64 to 2048 (KB)")
    f = files(folder); size = 0
    if "main.lua" not in f: bad("main.lua is missing")
    if len(f) > 64: bad("64 files at most")
    for n in f:
        if not re.fullmatch(r"[A-Za-z0-9 _.-]{1,40}", n): bad(f"file name {n}: only letters, digits, space and _ - .")
        s = os.path.getsize(os.path.join(folder, n)); size += s
        if s > 1000000: bad(f"{n} is larger than 1 MB")
    if size > 1900000: bad("the app is larger than 1.9 MB")
    if "icon.png" in f:
        d = open(os.path.join(folder, "icon.png"), "rb").read(24)
        if d[:8] != b"\x89PNG\r\n\x1a\n" or struct.unpack(">II", d[16:24]) != (56, 56): bad("icon.png must be a PNG with 56 x 56 pixels")
    return j
def files(folder): return sorted(n for n in os.listdir(folder) if os.path.isfile(os.path.join(folder, n)) and n[0] not in ".~")
def pack(folder, out):                               # the same app always gives the same file
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        for n in files(folder): i = zipfile.ZipInfo(n, (2026, 1, 1, 0, 0, 0)); i.compress_type = zipfile.ZIP_DEFLATED; z.writestr(i, open(os.path.join(folder, n), "rb").read())
if __name__ == "__main__":
    a = sys.argv[1:]; out = "."
    if "--out" in a: i = a.index("--out"); out = a[i + 1]; del a[i:i + 2]
    if not a: raise SystemExit(__doc__)
    for f in a: j = check(f); p = os.path.join(out, j["id"] + ".tapp"); pack(f, p); print(p, os.path.getsize(p), "bytes")
