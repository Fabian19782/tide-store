"""try.py FOLDER [--port COM13]: packs an app, sends it to the phone over USB, installs and starts it, then shows what it prints (Ctrl+C ends).
Needs Python with pyserial:  pip install pyserial"""
import os, sys, tempfile, time
import serial
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import pack
a = sys.argv[1:]; port = "COM13"; secs = 1e9
if "--port" in a: i = a.index("--port"); port = a[i + 1]; del a[i:i + 2]
if "--for" in a: i = a.index("--for"); secs = float(a[i + 1]); del a[i:i + 2]
if len(a) != 1: raise SystemExit(__doc__)
j = pack.check(a[0]); t = os.path.join(tempfile.gettempdir(), j["id"] + ".tapp"); pack.pack(a[0], t); d = open(t, "rb").read()
p = serial.Serial(); p.port, p.baudrate, p.timeout = port, 115200, 2; p.dtr = p.rts = False; p.open(); time.sleep(.3); p.reset_input_buffer()
p.write(f"u {len(d)} {j['id']}.tapp\n".encode()); e = time.time() + 3; s = b""
while b"up go" not in s and time.time() < e: s += p.read(1)
if b"up go" not in s: raise SystemExit("The phone does not answer")
p.readline()
for i in range(0, len(d), 2048):
    p.write(d[i:i + 2048])
    if p.read(1) != b".": raise SystemExit("The transfer stopped")
time.sleep(.3); p.write(f"Y i /test/{j['id']}.tapp\n".encode()); p.timeout = .2; e = time.time() + secs
try:
    while time.time() < e:
        l = p.readline().decode("utf-8", "replace").rstrip()
        if l.startswith((f"[{j['id']}]", f"app {j['id']}", "box: ")) and not (l.startswith("box: ") and "'" in l): print(l, flush=True)
except KeyboardInterrupt: pass
