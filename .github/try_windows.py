"""Only for the branch: goes through Ichor in a real console of Windows, with a server that answers by a script."""
import http.server, json, os, re, subprocess, sys, tempfile, threading, time
import winpty

HOME = tempfile.mkdtemp(); PROJECT = os.path.join(HOME, "my project"); os.makedirs(os.path.join(PROJECT, "src"))
ICHOR = os.path.abspath("ichor.exe"); bodies = []; answers = []; bad = []
def write(name, data): open(os.path.join(PROJECT, name), "wb").write(data)
write("a.txt", b"one\r\ntwo\r\nthree\r\n"); write(".env", b"KEY=DUMMY-SECRET"); write("src/b.ts", b"export const b = 1\n")
subprocess.run(["git", "init", "-q"], cwd=PROJECT)
PNG = bytes.fromhex("89504e470d0a1a0a0000000d4948445200000001000000010802000000907753de0000000c49444154789c63f8af600000037101506124d89e0000000049454e44ae426082")
open(os.path.join(HOME, "shot 1.png"), "wb").write(PNG)

class Model(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self): self.send_response(200); self.end_headers(); self.wfile.write(b'{"data":[{"id":"m"}]}')
    def do_POST(self):
        bodies.append(json.loads(self.rfile.read(int(self.headers["Content-Length"]))))
        a = answers.pop(0) if answers else "Nothing."; time.sleep(PAUSE[0])
        d = {"content": a} if isinstance(a, str) else {"tool_calls": [{"index": i, "id": f"c{len(bodies)}{i}", "type": "function", "function": {"name": n, "arguments": json.dumps(g)}} for i, (n, g) in enumerate(a)]}
        self.send_response(200); self.end_headers()
        self.wfile.write(b"data: " + json.dumps({"choices": [{"index": 0, "delta": d, "finish_reason": "stop"}]}).encode() + b"\n\n")
server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), Model); threading.Thread(target=server.serve_forever, daemon=True).start()
ENV = {k: v for k, v in os.environ.items() if not k.startswith("ICHOR_") and k != "HOME"}; ENV.update(USERPROFILE=HOME, ICHOR_ENDPOINT=f"http://127.0.0.1:{server.server_port}", ICHOR_API_KEY="k")
def check(name, ok, more=""): print("ok  " if ok else "BAD ", name, "" if ok else ascii(str(more))[-700:], flush=True); ok or bad.append(name)
def told(n=0):
    t = [m["content"] for m in bodies[-1]["messages"] if m["role"] == "tool"]
    return t[-1 - n] if len(t) > n else f"nothing after {time.time() - START:.0f} s"
START = time.time(); PAUSE = [0]

# without a console
answers[:] = [[("read_file", {"path": "a.txt"})], [("edit_file", {"path": "a.txt", "old": "one\ntwo", "new": "1\n2"}), ("run", {"command": "whoami"}), ("read_file", {"path": ".env"}), ("read_file", {"path": ".env."}), ("read_file", {"path": "src\\b.ts"}), ("list_files", {"folder": "."})], "Done."]
r = subprocess.run([ICHOR, "--yes", "--model", "m", "go"], cwd=PROJECT, env=ENV, capture_output=True, timeout=90); out = r.stdout.decode("utf8", "replace") + r.stderr.decode("utf8", "replace")
check("a script works", r.returncode == 0 and "Done." in out, out)
if bodies: 
    t = [m["content"] for m in bodies[-1]["messages"] if m["role"] == "tool"]; print(ascii(t)[:1500])
    check("edits keep the line ends", open(os.path.join(PROJECT, "a.txt"), "rb").read() == b"1\r\n2\r\nthree\r\n"); check("no command without a sandbox in a script", "no sandbox" in t[2], t[2]); check("secrets are refused", all(x.startswith("error") for x in t[3:5]), t[3:5]); check("backslashes work", "export const b" in t[5], t[5])

# in a console
class Console:
    def __init__(self, *args, size=(30, 100)):
        self.p = winpty.PtyProcess.spawn([ICHOR, *args], cwd=PROJECT, env=ENV, dimensions=size); self.all = ""; self.got = ""
        threading.Thread(target=self.pump, daemon=True).start()
    def pump(self):
        while True:
            try: self.got += self.p.read(65536)
            except EOFError: return
    def until(self, what, t=15):
        end = time.time() + t
        while time.time() < end:
            if what and re.search(what, plain(self.got), re.S): time.sleep(.3); break
            time.sleep(.05)
        g = self.got; self.all += g; self.got = ""; return plain(g)
    def key(self, k): self.p.write(k); time.sleep(.15)
def plain(t): return re.sub(r"\x1b(\[[0-9;?<>]*[a-zA-Z]|\][^\x07]*\x07|[78])", "", t)
c = Console("--model", "m"); o = c.until("commands"); check("it begins in a console, with its frame", "ICHOR" in o and "\u256d" in o and "\u2570" in o, o)
answers[:] = ["H\u00e9llo \U0001f600."]; c.key("hi"); c.key("\x1b[D"); c.key("X"); c.key("\r"); o = c.until("llo"); check("keys and arrows", bodies[-1]["messages"][-1]["content"].startswith("hXi"), bodies[-1]["messages"][-1]); check("words beyond ASCII", "H\u00e9llo" in o, o); c.until("commands")
answers[:] = [[("run", {"command": "Write-Output \"$env:USERNAME $(1+1) \u00e9\"; Get-Content .env"})], "Ran."]; c.key("run"); c.key("\r"); o = c.until("allow"); check("a command is asked for", "Write-Output" in o, o); c.key("y"); t0 = time.time(); o = c.until("Ran\\.", 40); print(f"     it took {time.time() - t0:.1f} s"); check("and runs in PowerShell", " 2 \u00e9" in told() and "exit status 0" in told(), told() + " | " + o); c.until("commands")
answers[:] = [[("run", {"command": "Start-Sleep 60"})], "Late."]; c.key("wait"); c.key("\r"); c.until("allow"); c.key("y"); time.sleep(3); t0 = time.time(); c.key("\x03"); o = c.until("stopped", 12); check("Ctrl-C stops a command, and not Ichor", "stopped" in o and time.time() - t0 < 6 and c.p.isalive(), o); time.sleep(1)
left = subprocess.run(["powershell", "-NoProfile", "-Command", "(Get-CimInstance Win32_Process | Where-Object { $_.Name -eq 'powershell.exe' -and $_.CommandLine -like '*EncodedCommand*' }).Count"], capture_output=True, text=True).stdout.strip(); check("nothing of it is left", left in ("", "0"), left)
answers[:] = ["A dot."]; c.until("commands", 3); c.key("\x1b[200~" + '"' + os.path.join(HOME, "shot 1.png") + '"' + "\x1b[201~"); c.key(" what"); c.key("\r"); c.until("A dot"); check("an image that is dragged in", isinstance(bodies[-1]["messages"][-1]["content"], list), bodies[-1]["messages"][-1])
answers[:] = [[("ask_agent", {"task": "look"}), ("ask_agent", {"task": "look too"})], "One found it.", "Two found it.", "Both."]; c.until("commands", 3); c.key("agents"); c.key("\r"); o = c.until("Both", 25); check("agents help", "found it" in told() and "found it" in told(1), o)
# writing while it works
def slowly(t):
    for k in t: c.key(k)
PAUSE[0] = 3; n = len(bodies); answers[:] = [[("read_file", {"path": "a.txt"})], "Seen it."]; c.until("commands", 3); c.key("look"); c.key("\r"); time.sleep(.8); slowly("use X"); c.key("\x1b[D"); c.key("\x7f"); c.key("t\u00e9 "); time.sleep(.3); o = c.until(None, .2); check("what is written is shown below", "uset\u00e9 X" in o, o); c.key("\r"); o = c.until("Seen it", 15)
last = bodies[n + 1]["messages"][-1]; check("the next step gets it", last["role"] == "user" and last["content"] == "uset\u00e9 X", last); check("and not a second time", len(bodies) == n + 2, len(bodies) - n)
answers[:] = [[("run", {"command": "echo x > made.txt"})], "Ran it."]; c.until("commands", 3); c.key("run it"); c.key("\r"); time.sleep(1); slowly("yes y"); o = c.until("waits until", 8); check("a question waits for a line", "waits until" in o and not os.path.exists(os.path.join(PROJECT, "made.txt")), o)
c.key("\x15"); o = c.until("allow", 5); time.sleep(.5); check("it asks once the line is gone", "arrows and Enter" in o, o); c.key("y"); o = c.until("Ran it", 40); check("and then takes the answer", os.path.exists(os.path.join(PROJECT, "made.txt")), o)
PAUSE[0] = 6; c.until("commands", 3); c.key("long"); c.key("\r"); time.sleep(1); slowly("half"); c.key("\x03"); o = c.until("stopped", 10); o += c.until("half", 5); check("Ctrl-C still stops, and the draft comes back", "stopped" in o and "half" in o, o); PAUSE[0] = 0; answers[:] = []; c.key("\x15")
answers[:] = [[("ask_person", {"question": "Which?", "choices": ["bun", "npm"]})], "Bun then."]; c.until("commands", 3); c.key("ask"); c.key("\r"); o = c.until("something else"); check("a question of the model", "Which?" in o and "bun" in o, o); c.key("1"); o = c.until("Bun then"); check("gets its answer", told() == "The person answered: bun", told())
c.until("commands", 3); c.key("!echo mine"); c.key("\r"); o = c.until("exit status 0", 20); check("a command of the person", "mine" in o, o)
subprocess.run(["powershell", "-NoProfile", "-STA", "-Command", "Add-Type -AssemblyName System.Windows.Forms,System.Drawing; [Windows.Forms.Clipboard]::SetImage((New-Object Drawing.Bitmap 4,4))"]); answers[:] = ["Empty."]; c.until("commands", 3); c.key("see "); c.key("\x16"); time.sleep(4); o = c.until("pasted|no image", 10); c.key("\r"); c.until("Empty"); check("an image that was copied", isinstance(bodies[-1]["messages"][-1]["content"], list), str(bodies[-1]["messages"][-1])[:300] + o)
c.until("commands", 3); c.key("/"); c.key("sta"); c.key("\r"); o = c.until("sandbox"); check("commands with /", "sandbox" in o, o)
c.key("\x03"); time.sleep(1.5); check("Ctrl-C with nothing written leaves", not c.p.isalive())
kept = [os.path.join(d, f) for d, _, fs in os.walk(os.path.join(HOME, ".config")) for f in fs]; check("the conversation is kept", any("sessions" in k for k in kept), kept)
print("BAD:", bad); sys.exit(1 if bad else 0)
