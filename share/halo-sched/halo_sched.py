import json, os, sys, time, re, subprocess, datetime as dt
H = os.path.expanduser("~")
DATA = H + "/.local/share/halo-sched/tasks.json"
CACHE = H + "/.cache/halo-sched"
VIEW = CACHE + "/view.json"
ICS = CACHE + "/cal.ics"
URLF = H + "/.config/halo-sched/ics_url"
FOLDER = "1RTo6ePoIcb8EF5XOfiXIx1NUuO2IxMMZ"
BANG = chr(33)
ASSIGN = re.compile(r"\b(due|exam|final|quiz|midterm|assignment|homework|project|paper|essay|makeup|deadline)\b", re.I)
os.makedirs(CACHE, exist_ok=True)
def load():
    try:
        with open(DATA) as f: return json.load(f)
    except Exception: return []
def save(t):
    tmp = DATA + ".tmp"
    with open(tmp, "w") as f: json.dump(t, f, indent=1)
    os.replace(tmp, DATA)
def parse_due(s):
    s = s.strip().lower(); today = dt.date.today()
    if s in ("today", "tod"): return today.isoformat()
    if s in ("tomorrow", "tmr", "tom"): return (today + dt.timedelta(days=1)).isoformat()
    m = re.fullmatch(r"(\d{1,2})/(\d{1,2})(?:/(\d{2,4}))?", s)
    if not m: return ""
    y = int(m.group(3)) if m.group(3) else today.year
    if y < 100: y += 2000
    try: d = dt.date(y, int(m.group(1)), int(m.group(2)))
    except ValueError: return ""
    if not m.group(3) and d < today - dt.timedelta(days=60): d = d.replace(year=y + 1)
    return d.isoformat()
def add(text):
    star = BANG in text
    text = text.replace(BANG, "").strip(); due = ""
    m = re.search(r"\bdue:(\S+)", text)
    if m:
        due = parse_due(m.group(1)); text = (text[:m.start()] + text[m.end():]).strip()
    if not text: return
    t = load()
    if any(x["text"].lower() == text.lower() and x["done"] == False for x in t): return
    t.append({"id": str(int(time.time() * 1000)), "text": text, "due": due, "star": star, "done": False})
    save(t); time.sleep(0.002)
def edit(op, tid):
    t = load()
    if op == "rm": t = [x for x in t if not x["id"] == tid]
    for x in t:
        if x["id"] == tid and op == "done": x["done"] = not x["done"]
        if x["id"] == tid and op == "star": x["star"] = not x["star"]
    save(t)
def label(d):
    if not d: return ""
    dd = dt.date.fromisoformat(d); n = (dd - dt.date.today()).days
    if n < 0: return "overdue"
    if n == 0: return "today"
    if n == 1: return "tomorrow"
    return dd.strftime("%a %-m/%-d")
def fetch():
    try: url = open(URLF).read().strip()
    except Exception: return
    if not url: return
    tmp = ICS + ".tmp"
    subprocess.run(["curl", "-sfL", "--max-time", "20", "-o", tmp, url])
    if os.path.exists(tmp) and os.path.getsize(tmp) > 0: os.replace(tmp, ICS)
def events():
    try:
        import icalendar, recurring_ical_events
        with open(ICS, "rb") as f: cal = icalendar.Calendar.from_ical(f.read())
        now = dt.datetime.now().astimezone()
        evs = recurring_ical_events.of(cal).between(now, now + dt.timedelta(days=7))
    except Exception:
        return [{"title": "calendar not loaded yet", "when": "", "sort": ""}]
    out = []
    for e in evs:
        s = e.get("DTSTART").dt
        if isinstance(s, dt.datetime):
            s = s.astimezone(); when = s.strftime("%a %-I:%M %p")
        else:
            when = s.strftime("%a") + " all day"
        out.append({"title": str(e.get("SUMMARY", "")), "when": when, "sort": s.isoformat(), "assign": bool(ASSIGN.search(str(e.get("SUMMARY", ""))))})
    out.sort(key=lambda x: x["sort"])
    return out[:15]
def build():
    t = sorted(load(), key=lambda x: (x["done"], not x["star"], x["due"] or "9999", x["id"]))
    for x in t: x["label"] = label(x["due"])
    ev = events()
    nx = next((x for x in t if x["done"] == False), None)
    if nx: n = {"text": nx["text"], "when": nx["label"]}
    elif ev and ev[0]["when"]: n = {"text": ev[0]["title"], "when": ev[0]["when"]}
    else: n = {"text": "nothing scheduled", "when": ""}
    tmp = VIEW + ".tmp"
    with open(tmp, "w") as f:
        json.dump({"next": n, "events": ev, "tasks": t, "at": dt.datetime.now().strftime("%-I:%M %p")}, f)
    os.replace(tmp, VIEW)
def sync():
    inbox = CACHE + "/inbox"; os.makedirs(inbox, exist_ok=True)
    R = ["rclone", "--drive-root-folder-id", FOLDER]
    try: subprocess.run(R + ["move", "gdrive:", inbox, "--include", "ADD_*"], timeout=120)
    except Exception: pass
    for fn in sorted(os.listdir(inbox)):
        p = os.path.join(inbox, fn)
        with open(p, encoding="utf-8") as f:
            for line in f:
                line = line.strip().lstrip("-* ").replace("[ ]", "").strip()
                if line: add(line)
        os.remove(p)
    if os.path.exists(DATA):
        try: subprocess.run(R + ["copyto", DATA, "gdrive:tasks.json"], timeout=120)
        except Exception: pass
cmd = sys.argv[1] if len(sys.argv) > 1 else "build"
arg = " ".join(sys.argv[2:])
if cmd == "add": add(arg)
elif cmd in ("done", "star", "rm"): edit(cmd, arg)
elif cmd == "cleardone": save([x for x in load() if x["done"] == False])
elif cmd == "sync": fetch(); sync()
build()
