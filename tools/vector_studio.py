#!/usr/bin/env python3
import base64, copy, io, json, math, os, subprocess, sys, threading, webbrowser
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build_eon_demo as bc
import build_fluke2_demo as f2

PAL = f2.build_fluke2_palette().tolist()
STATE = {"project": copy.deepcopy(bc.DEFAULT_PROJECT)}

HTML_PAGE = """<!DOCTYPE html>
<html lang="pl">
<head>
<meta charset="utf-8">
<title>Amiga 1200 / THEA1200 — Amiga 1200 Vector Studio (v1.2.0)</title>
<style>
  body { margin:0; font-family: system-ui, sans-serif; background:#0f131f; color:#e2e8f0; display:flex; flex-direction:column; height:100vh; }
  header { background:#182035; padding:10px 18px; display:flex; align-items:center; gap:12px; border-bottom:1px solid #2b3a5e; }
  header h1 { font-size:16px; margin:0; color:#38bdf8; }
  input, select, button { background:#0b0f19; color:#f8fafc; border:1px solid #334155; border-radius:6px; padding:6px 10px; font-size:13px; }
  button { cursor:pointer; font-weight:600; transition:0.15s; }
  button:hover { filter:brightness(1.15); }
  .btn-green { background:#0d9488; border-color:#14b8a6; }
  .btn-blue { background:#2563eb; border-color:#3b82f6; }
  .btn-orange { background:#d97706; border-color:#f59e0b; }
  .btn-red { background:#dc2626; border-color:#ef4444; }
  .main { display:flex; flex:1; gap:14px; padding:14px; overflow:hidden; }
  .left { width:460px; display:flex; flex-direction:column; gap:10px; background:#161d2f; padding:12px; border-radius:10px; border:1px solid #26324d; overflow-y:auto; }
  .right { flex:1; display:flex; flex-direction:column; align-items:center; justify-content:center; background:#161d2f; padding:12px; border-radius:10px; border:1px solid #26324d; }
  .cue-list { display:flex; flex-direction:column; gap:6px; max-height:190px; overflow-y:auto; }
  .cue-item { padding:8px 10px; background:#0b0f19; border:1px solid #293548; border-radius:6px; cursor:pointer; font-family:monospace; font-size:12px; }
  .cue-item.active { border-color:#38bdf8; background:#132544; }
  .row { display:flex; gap:8px; align-items:center; margin-bottom:6px; }
  .row label { width:110px; font-size:12px; color:#94a3b8; }
  .row input[type=text] { flex:1; font-family:monospace; }
  canvas { border:2px solid #38bdf8; border-radius:4px; image-rendering:pixelated; background:#000018; }
  #status { margin-top:8px; font-size:13px; color:#7dd3fc; min-height:20px; }
</style>
</head>
<body>
<header>
  <h1>🎬 Amiga 1200 / THEA1200 — Amiga 1200 Vector Studio (HI + COLOR)</h1>
  <input id="projTitle" type="text" style="width:260px" placeholder="Tytuł misji...">
  <select id="projMood" onchange="syncForm()" title="Generator muzyki .MOD"><option value="briefing">MOD: Orbital Briefing</option><option value="action">MOD: Action Intercept</option><option value="suspense">MOD: Deep Anomaly</option><option value="victory">MOD: Sector Victory</option></select>
  <select id="projEngine" onchange="syncForm()"><option value="color">Silnik: COLOR (Eon)</option><option value="hi">Silnik: HI (Blitter AA)</option></select>
  <select id="projMode" onchange="syncForm()"><option value="game">Tryb: Narrator + Letterbox</option><option value="standalone">Tryb: Pełny Ekran (Demo)</option></select>
  <select id="projProfile">
    <option value="thea1200">THEA1200 (JIT)</option>
    <option value="standard">Standard 020</option>
    <option value="060">Turbo MC68060</option>
  </select>
  <button class="btn-orange" onclick="addTitleScreen()">🖼️ + Plansza Tytułowa</button>
  <button class="btn-blue" onclick="exportJson()">Pobierz .JSON</button>
</header>
<div class="main">
  <div class="left">
    <div style="display:flex; justify-content:space-between; align-items:center;">
      <strong style="color:#fbbf24; font-size:13px;">Oś czasu ujęć i narratora</strong>
      <div>
        <button class="btn-blue" onclick="autoGen()">🎲 Auto-Generuj</button>
        <button class="btn-green" onclick="addCue()">+ Ujęcie</button>
        <button class="btn-red" onclick="delCue()">Usuń</button>
      </div>
    </div>
    <div id="cueList" class="cue-list"></div>

    <div style="border-top:1px solid #293548; padding-top:8px;">
      <div class="row">
        <label>Scena 3D:</label>
        <select id="cueScene" onchange="syncForm()">
          <option value="titlescreen">GEN: Plansza Tytułowa AGA (256 kol.)</option>
          <option value="text3d">GEN: Własny Napis 3D</option><option value="knot3d">GEN: Węzeł 3D Knot (p,q)</option><option value="crystal3d">GEN: Kryształ 3D (Twist)</option><option value="terrain3d">GEN: Falujący Teren 3D</option><option value="title3d">title3d (FLUKE 2)</option>
          <option value="viper3d">viper3d (Myśliwiec 3D)</option>
          <option value="torus3d">torus3d (Cyber Torus 3D)</option>
          <option value="geodesic3d">geodesic3d (Anomalia 3D)</option>
        </select>
        <label style="width:55px; margin-left:6px;">Czas(s):</label>
        <input id="cueDur" type="number" step="0.5" min="1" max="20" style="width:60px" onchange="syncForm()">
      </div>
      <div class="row">
        <label>Efekt SFX (AUD3):</label>
        <select id="cueSfx" onchange="syncForm()">
          <option value="whoosh">whoosh (Przejście kamery)</option>
          <option value="alert">alert (Alarm taktyczny)</option>
          <option value="blip">blip (Maszyna do pisania)</option>
          <option value="none">none (Brak)</option>
        </select>
      </div>
      <div class="row"><label>Napis 3D / P,Q:</label><input id="cueText3d" type="text" value="AMIGA" maxlength="8" style="width:95px" oninput="syncForm()" title="Własny napis 3D"><input id="cueP" type="number" value="3" min="1" max="7" style="width:48px" oninput="syncForm()" title="Knot P / Spikes"><input id="cueQ" type="number" value="5" min="1" max="9" style="width:48px" oninput="syncForm()" title="Knot Q / Twist"><input id="palSeed" type="number" value="0" min="0" max="9999" style="width:65px" oninput="syncForm()" title="Ziarno palety kolorów AGA (0=domyślna)"></div>
      <div class="row"><label>Linia 1 (Góra):</label><input id="cueL1" type="text" maxlength="40" oninput="syncForm()"></div>
      <div class="row"><label>Linia 2 (Środek):</label><input id="cueL2" type="text" maxlength="40" oninput="syncForm()"></div>
      <div class="row"><label>Linia 3 (Stopka):</label><input id="cueL3" type="text" maxlength="40" oninput="syncForm()"></div>
    </div>

    <div style="border-top:1px solid #293548; padding-top:8px; font-size:12px; color:#94a3b8;">
      Plik audio (<code>.mod</code> / <code>.mp3</code> / <code>.wav</code> / <code>.ogg</code> / <code>.flac</code> / <code>.iff</code> lub puste = generator .MOD):<div class="row" style="margin-top:6px;"><input id="audioPath" type="text" placeholder="Puste = wbudowany generator .MOD + SFX..." oninput="syncForm()"></div>
    </div>
  </div>

  <div class="right">
    <canvas id="prev" width="640" height="512"></canvas>
    <div id="status">Gotowy. Edytuj ujęcia po lewej i kliknij „Buduj i Uruchom w FS-UAE”.</div>
    <div style="display:flex; gap:10px; margin-top:8px;">
      <button class="btn-green" onclick="buildAndRun()">▶ Buduj i Uruchom w FS-UAE</button>
      <button class="btn-orange" onclick="exportInclude()">Eksportuj cutscene_export.i do Gry 3D</button>
    </div>
  </div>
</div>

<script>
let project = null;
let sel = 0;
let tick = 0;

async function init() {
  const r = await fetch('/api/project');
  project = await r.json();
  document.getElementById('projTitle').value = project.title;
  document.getElementById('projProfile').value = project.profile || 'thea1200';
  renderList();
  loadForm();
  setInterval(drawPreview, 40);
}

function renderList() {
  const box = document.getElementById('cueList');
  box.innerHTML = '';
  project.cues.forEach((c, i) => {
    const div = document.createElement('div');
    div.className = 'cue-item' + (i === sel ? ' active' : '');
    div.textContent = `#${i+1} [${c.scene} | ${c.duration_sec}s | SFX:${c.sfx}] ${c.line1}`;
    div.onclick = () => { sel = i; tick = 0; renderList(); loadForm(); };
    box.appendChild(div);
  });
}

function loadForm() {
  const c = project.cues[sel];
  if (!c) return;
  document.getElementById('cueScene').value = c.scene;
  document.getElementById('cueDur').value = c.duration_sec;
  document.getElementById('cueSfx').value = c.sfx;
  document.getElementById('cueText3d').value = c.text3d || 'AMIGA';
  document.getElementById('cueP').value = c.p || 3;
  document.getElementById('cueQ').value = c.q || 5;
  document.getElementById('cueL1').value = c.line1;
  document.getElementById('cueL2').value = c.line2;
  document.getElementById('cueL3').value = c.line3;
}

function syncForm() {
  const c = project.cues[sel];
  if (!c) return;
  project.title = document.getElementById('projTitle').value;
  project.profile = document.getElementById('projProfile').value;
  project.mood = document.getElementById('projMood').value;
  c.scene = document.getElementById('cueScene').value;
  c.duration_sec = parseFloat(document.getElementById('cueDur').value) || 3.5;
  c.sfx = document.getElementById('cueSfx').value;
  c.text3d = document.getElementById('cueText3d').value.toUpperCase();
  c.p = parseInt(document.getElementById('cueP').value) || 3;
  c.q = parseInt(document.getElementById('cueQ').value) || 5;
  c.spikes = c.p; c.twist = (c.q * 0.15);
  project.pal_seed = parseInt(document.getElementById('palSeed').value) || 0;
  c.line1 = document.getElementById('cueL1').value.toUpperCase();
  c.line2 = document.getElementById('cueL2').value.toUpperCase();
  c.line3 = document.getElementById('cueL3').value.toUpperCase();
  renderList();
}

function autoGen() {
  const presets = {
    briefing: [
      {scene:"title3d", duration_sec:3.5, sfx:"whoosh", line1:"ORBITAL CMD: MISSION BRIEFING.", line2:"ALL VECTOR SYSTEMS ONLINE.", line3:"[FIRE / LMB] NEXT"},
      {scene:"viper3d", duration_sec:4.0, sfx:"alert", line1:"VIPER WING READY FOR LAUNCH.", line2:"TARGET SECTOR LOCKED AT 50 FPS.", line3:"[FIRE / LMB] LAUNCH"}
    ],
    action: [
      {scene:"viper3d", duration_sec:3.0, sfx:"alert", line1:"WARNING: ENEMY SQUADRON INBOUND!", line2:"ENGAGE AFTERBURNERS NOW!", line3:"[FIRE / LMB] INTERCEPT"},
      {scene:"torus3d", duration_sec:3.5, sfx:"whoosh", line1:"ENTERING HYPERSPACE GATE.", line2:"HOLD STEADY ON VECTOR COURSE.", line3:"[FIRE / LMB] ENGAGE"}
    ],
    suspense: [
      {scene:"geodesic3d", duration_sec:4.0, sfx:"alert", line1:"ANOMALY DETECTED IN DEEP SPACE.", line2:"GEODESIC CORE RADIATION RISING.", line3:"[FIRE / LMB] INVESTIGATE"},
      {scene:"torus3d", duration_sec:3.5, sfx:"blip", line1:"SCANNER: UNKNOWN ENERGY FIELD.", line2:"PROCEED WITH CAUTION, PILOT.", line3:"[FIRE / LMB] ENTER"}
    ],
    victory: [
      {scene:"title3d", duration_sec:3.5, sfx:"whoosh", line1:"MISSION ACCOMPLISHED, COMMANDER!", line2:"SECTOR SECURED. RETURNING TO BASE.", line3:"[FIRE / LMB] CONTINUE"}
    ]
  };
  const m = document.getElementById("projMood").value || "briefing";
  project.mood = m;
  project.cues = JSON.parse(JSON.stringify(presets[m] || presets.briefing));
  sel = 0; tick = 0; renderList(); loadForm();
  document.getElementById("status").textContent = "Wygenerowano automatycznie sceny, dialogi i muzyke .MOD (" + m + ")!";
}
let titleImgObj = new Image();
let lastTitleUrl = "";
function addTitleScreen() {
  project.cues.unshift({
    scene: "titlescreen", duration_sec: 3.5, sfx: "whoosh",
    line1: document.getElementById("projTitle").value.toUpperCase() || "AMIGA 1200 SHOWCASE",
    line2: "256-COLOR AGA TITLE SCREEN READY.",
    line3: "[FIRE / LMB] START"
  });
  sel = 0; tick = 0; renderList(); loadForm();
  document.getElementById("status").textContent = "Dodano Plansze Tytulowa AGA (256 kolorow) na poczatek osi czasu!";
}
function addCue() {
  project.cues.push({
    scene: 'viper3d', duration_sec: 3.5, sfx: 'blip',
    line1: 'NOWY ROZKAZ OPERACYJNY.', line2: 'WEKTORY GOTOWE DO AKCJI.', line3: '[FIRE / LMB] DALEJ'
  });
  sel = project.cues.length - 1;
  tick = 0;
  renderList();
  loadForm();
}

function delCue() {
  if (project.cues.length > 1) {
    project.cues.splice(sel, 1);
    sel = Math.max(0, sel - 1);
    renderList();
    loadForm();
  }
}

function drawPreview() {
  const c = project.cues[sel];
  if (!c) return;
  const ctx = document.getElementById('prev').getContext('2d');
  // Copper gradient
  const bands = [[0,88,'#000222'],[88,168,'#001144'],[168,248,'#002266'],[248,328,'#113388'],[328,424,'#001333'],[424,512,'#000011']];
  bands.forEach(([y0, y1, col]) => { ctx.fillStyle = col; ctx.fillRect(0, y0, 640, y1 - y0); });

  // Scena 3D
  const t = tick * 0.08;
  ctx.save();
  if (c.scene === 'viper3d') {
    const ox = Math.sin(t) * 50, oy = Math.cos(t) * 16;
    ctx.fillStyle = '#7dd3fc';
    ctx.beginPath(); ctx.moveTo(320+ox, 110); ctx.lineTo(220, 250+oy); ctx.lineTo(320, 220); ctx.lineTo(420, 250-oy); ctx.closePath(); ctx.fill();
    ctx.fillStyle = '#f59e0b'; ctx.fillRect(300, 224, 40, 18);
  } else if (c.scene === 'torus3d') {
    for (let k=0; k<12; k++) {
      const a = t + k * (Math.PI*2/12);
      ctx.fillStyle = k % 2 ? '#4ade80' : '#14b8a6';
      ctx.beginPath(); ctx.arc(320 + Math.cos(a)*90, 190 + Math.sin(a)*55, 26, 0, Math.PI*2); ctx.fill();
    }
  } else if (c.scene === 'geodesic3d') {
    ctx.fillStyle = '#c084fc';
    ctx.beginPath();
    for (let k=0; k<10; k++) {
      const r = k % 2 === 0 ? 96 : 48;
      const a = t + k * 0.628;
      const px = 320 + Math.cos(a)*r, py = 190 + Math.sin(a)*r*0.86;
      if (k===0) ctx.moveTo(px, py); else ctx.lineTo(px, py);
    }
    ctx.closePath(); ctx.fill();
  } else if (c.scene === 'knot3d') {
    const p = c.p || 3, q = c.q || 5;
    for (let i=0; i<32; i++) {
      const u = t + (i / 32) * Math.PI * 2;
      const r = 65 + 26 * Math.cos(q * u);
      ctx.fillStyle = i % 2 ? '#38bdf8' : '#f472b6';
      ctx.beginPath(); ctx.arc(320 + r*Math.cos(p*u), 185 + r*Math.sin(p*u)*0.75, 14, 0, Math.PI*2); ctx.fill();
    }
  } else if (c.scene === 'crystal3d') {
    const sp = (c.p || 6) * 2;
    ctx.fillStyle = '#34d399'; ctx.beginPath();
    for (let k=0; k<sp; k++) {
      const r = k % 2 === 0 ? 105 : 42;
      const a = t + (k * Math.PI * 2) / sp;
      const px = 320 + Math.cos(a)*r, py = 185 + Math.sin(a)*r*0.85;
      if (k===0) ctx.moveTo(px, py); else ctx.lineTo(px, py);
    }
    ctx.closePath(); ctx.fill();
  } else if (c.scene === 'terrain3d') {
    ctx.strokeStyle = '#4ade80'; ctx.lineWidth = 2;
    for (let gz=0; gz<6; gz++) {
      ctx.beginPath();
      for (let gx=0; gx<8; gx++) {
        const px = 140 + gx * 52, py = 135 + gz * 22 + Math.sin(gx*0.9 + t*2)*14;
        if (gx===0) ctx.moveTo(px, py); else ctx.lineTo(px, py);
      }
      ctx.stroke();
    }
  } else if (c.scene === 'titlescreen') {
    const tUrl = "/api/title_preview?title=" + encodeURIComponent(project.title || "AMIGA 1200") + "&sub=" + encodeURIComponent(c.line2 || "50 FPS PAL AGA") + "&seed=" + encodeURIComponent(project.pal_seed || 2026);
    if (tUrl !== lastTitleUrl) { lastTitleUrl = tUrl; titleImgObj.src = tUrl; }
    if (titleImgObj.complete && titleImgObj.naturalWidth > 0) {
      ctx.drawImage(titleImgObj, 0, 0, 640, 512);
    }
  } else {
    const label = (c.scene === 'text3d' ? (c.text3d || 'AMIGA') : 'FLUKE / BRIEFING 3D');
    ctx.fillStyle = '#1e3a8a'; ctx.fillRect(140, 130, 360, 110);
    ctx.strokeStyle = '#7dd3fc'; ctx.lineWidth = 4; ctx.strokeRect(140, 130, 360, 110);
    ctx.fillStyle = '#e0f2fe'; ctx.font = 'bold 28px monospace'; ctx.fillText(label, 185, 195);
  }
  ctx.restore();

  // Plynny wjazd Letterbox (0 -> 48 px na 640x512)
  const barH = Math.min(48, tick * 4);
  ctx.fillStyle = '#000000';
  ctx.fillRect(0, 0, 640, barH);
  ctx.fillRect(0, 512 - barH, 640, barH);

  // Okno narratora + portret + typewriter
  if (barH >= 36) {
    ctx.fillStyle = '#1d4ed8'; ctx.fillRect(32, 356, 576, 130);
    ctx.strokeStyle = '#e0f2fe'; ctx.lineWidth = 3; ctx.strokeRect(32, 356, 576, 130);
    // Portret pilota
    ctx.fillStyle = '#1e3a8a'; ctx.fillRect(44, 364, 96, 114);
    ctx.fillStyle = '#38bdf8'; ctx.fillRect(70, 374, 44, 22);
    ctx.fillStyle = '#4ade80'; ctx.fillRect(70, 396, 44, 48);
    ctx.fillStyle = '#fef08a'; ctx.fillRect(74, 406, 36, 8);
    const nChars = Math.max(1, (tick - 8) * 2);
    const total = c.line1.length + c.line2.length;
    const talking = (nChars < total) && ((tick % 4) < 2);
    ctx.fillStyle = talking ? '#ffffff' : '#14532d';
    ctx.fillRect(82, 430, 20, talking ? 7 : 3);
    ctx.fillStyle = '#9333ea'; ctx.fillRect(54, 448, 76, 28);

    // Tekst maszyny do pisania
    ctx.fillStyle = '#ffffff'; ctx.font = 'bold 16px monospace';
    ctx.fillText(c.line1.slice(0, nChars), 156, 388);
    const rem = Math.max(0, nChars - c.line1.length);
    ctx.fillText(c.line2.slice(0, rem), 156, 414);
    if (nChars >= total) {
      ctx.fillStyle = '#fde047';
      ctx.fillText(c.line3, 156, 452);
    }
  }
  tick++;
}

async function buildAndRun() {
  syncForm();
  document.getElementById('status').textContent = 'Kompilacja vasmm68k_mot + uruchamianie FS-UAE...';
  const r = await fetch('/api/build', { method:'POST', body: JSON.stringify(project) });
  const res = await r.json();
  document.getElementById('status').textContent = res.msg;
}

async function exportInclude() {
  syncForm();
  const r = await fetch('/api/export_i', { method:'POST', body: JSON.stringify(project) });
  const res = await r.json();
  document.getElementById('status').textContent = res.msg;
}

function exportJson() {
  syncForm();
  const blob = new Blob([JSON.stringify(project, null, 2)], {type:'application/json'});
  const a = document.createElement('a'); a.href = URL.createObjectURL(blob); a.download = 'cutscene_project.json'; a.click();
}

init();
</script>
</body>
</html>
"""

class Handler(BaseHTTPRequestHandler):
    def log_message(self, *_args):
        pass

    def _send_json(self, obj):
        data = json.dumps(obj).encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        if self.path.startswith("/api/title_preview"):
            import urllib.parse
            qs = urllib.parse.parse_qs(urllib.parse.urlparse(self.path).query)
            t_str = qs.get("title", ["AMIGA 1200"])
            s_str = qs.get("sub", ["VECTOR ENGINE v1.2"])
            seed_v = int(qs.get("seed", ["2026"]))
            im = tsg.render_procedural_title(t_str, s_str, seed_v)
            buf = io.BytesIO()
            im.save(buf, format="PNG")
            data = buf.getvalue()
            self.send_response(200)
            self.send_header("Content-Type", "image/png")
            self.send_header("Content-Length", str(len(data)))
            self.end_headers()
            self.wfile.write(data)
            return
        if self.path == "/api/project":
            self._send_json(STATE["project"])
            return
        body = HTML_PAGE.encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_POST(self):
        length = int(self.headers.get("Content-Length", "0"))
        proj = json.loads(self.rfile.read(length).decode("utf-8"))
        STATE["project"] = proj
        if self.path == "/api/build":
            try:
                zip_p = bc.build_cutscene(proj, "releases/cutscene_creator", export_i_only=False)
                subprocess.Popen(("fs-uae", "--amiga_model=A1200", "--cpu=68020", "--fast_memory=8192",
                                  "--chip_memory=2048", "--jit_compiler=1", "--video_standard=PAL",
                                  "--floppy_drive_0=", f"--hard_drive_0={zip_p}"))
                self._send_json({"ok": True, "msg": f"Gotowe! Uruchomiono FS-UAE ({os.path.basename(zip_p)})"})
            except Exception as e:
                self._send_json({"ok": False, "msg": f"Błąd kompilacji: {e}"})
        elif self.path == "/api/export_i":
            try:
                exp = bc.build_cutscene(proj, "releases/cutscene_creator", export_i_only=True)
                self._send_json({"ok": True, "msg": f"Wyeksportowano moduł do gry 3D: {exp}"})
            except Exception as e:
                self._send_json({"ok": False, "msg": f"Błąd eksportu: {e}"})

def main():
    port = 8765
    ThreadingHTTPServer.allow_reuse_address = True
    ThreadingHTTPServer.allow_reuse_address = True
    srv = ThreadingHTTPServer(("127.0.0.1", port), Handler)
    url = f"http://127.0.0.1:{port}"
    print(f"[*] Amiga 1200 Vector Studio dziala pod adresem: {url}", flush=True)
    threading.Timer(0.4, lambda: webbrowser.open(url)).start()
    srv.serve_forever()

if __name__ == "__main__":
    main()
