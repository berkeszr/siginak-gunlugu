# usage: python3 render.py clip.json outdir
import sys, json, subprocess, os, numpy as np
SR = 44100
spec = json.load(open(sys.argv[1])); od = sys.argv[2]; os.makedirs(od, exist_ok=True)
name = spec["name"]; tmp = f"/home/user/vid/tmp/{name}"; os.makedirs(tmp, exist_ok=True)
_cache = {}
def load(p):
    if p not in _cache:
        raw = subprocess.run(["ffmpeg","-v","error","-i",p,"-ac","1","-ar",str(SR),"-f","f32le","-"],capture_output=True,check=True).stdout
        _cache[p] = np.frombuffer(raw, np.float32).copy()
    return _cache[p]
rng = np.random.default_rng(7)
def env(n, a=0.002, d=0.2):
    t = np.arange(n)/SR; return np.minimum(1, t/a) * np.exp(-t/d)
def knock(k=3, gap=0.5, gain=0.9):
    one = int(0.45*SR); t = np.arange(one)/SR
    body = (np.sin(2*np.pi*62*t)*1.0 + np.sin(2*np.pi*118*t)*0.5 + np.sin(2*np.pi*176*t)*0.3 + np.sin(2*np.pi*263*t)*0.2) * env(one, 0.002, 0.09)
    click = rng.normal(0,1,one) * env(one, 0.0005, 0.008) * 0.6
    s = body + click; out = np.zeros(int(gap*SR*(k-1))+one)
    for i in range(k): o=int(i*gap*SR); out[o:o+one] += s
    return gain*out/np.abs(out).max()
def soft_knock(): return knock(3, 0.6, 0.45)
def bang():  # distant door slam in wind
    n=int(1.6*SR); t=np.arange(n)/SR
    w = np.convolve(rng.normal(0,1,n), np.ones(400)/400, 'same')*0.25*np.sin(np.pi*t/1.6)
    b = knock(1,0.5,0.6); w[int(0.5*SR):int(0.5*SR)+len(b)] += b*0.7; return w
def bells(slow=False, n_b=10, fade_out=False):
    dur = 3.0 if not slow else 4.0; n=int(dur*SR); out=np.zeros(n); t0=0
    times = np.cumsum(rng.uniform(0.18,0.32,n_b) * (1.8 if slow else 1)); 
    for i,tt in enumerate(times):
        if tt > dur-0.6: break
        f = rng.choice([2093, 2349, 2637, 3136]); m=int(0.6*SR); t=np.arange(m)/SR
        s = (np.sin(2*np.pi*f*t)+0.4*np.sin(2*np.pi*f*2.76*t))*env(m,0.001,0.15)
        o=int(tt*SR); amp = (0.3+0.5*i/len(times)) if not fade_out else (0.8-0.6*i/len(times))
        out[o:o+m] += s[:len(out[o:o+m])]*amp
    return 0.35*out/np.abs(out).max()
def steps(k=6, heavy=False):
    gap=0.42 if not heavy else 0.5; one=int(0.25*SR); t=np.arange(one)/SR; out=np.zeros(int(gap*k*SR)+one)
    for i in range(k):
        s = (np.sin(2*np.pi*(70 if heavy else 90)*t)*env(one,0.003,0.05) + rng.normal(0,1,one)*env(one,0.001,0.02)*0.3)
        o=int((i*gap+rng.uniform(0,0.06))*SR); out[o:o+one]+=s*(0.5+0.5*(i%2))
    return 0.6*out/np.abs(out).max()
def engines(far=False):
    n=int(4*SR); t=np.arange(n)/SR
    x = np.convolve(rng.normal(0,1,n), np.ones(220)/220,'same')*3 + 0.3*np.sin(2*np.pi*48*t)*(1+0.3*np.sin(2*np.pi*0.7*t))
    x *= np.minimum(1,t/1.5)*np.minimum(1,(4-t)/1.0)
    return (0.12 if far else 0.45)*x/np.abs(x).max()
def drone_drop():
    n=int(3*SR); t=np.arange(n)/SR
    buzz = np.sign(np.sin(2*np.pi*180*t))*0.15*np.sin(np.pi*np.minimum(t/2.0,1))*(t<2.0)
    out = buzz; th = knock(1,0.5,0.8); o=int(2.1*SR); out[o:o+len(th)] += th[:n-o]; return out*0.7
def scrape():
    n=int(1.6*SR); t=np.arange(n)/SR
    x = rng.normal(0,1,n); x = x - np.convolve(x, np.ones(30)/30,'same')
    x *= (0.5+0.5*np.sin(2*np.pi*3*t))*np.sin(np.pi*t/1.6)
    x += 0.2*np.sin(2*np.pi*(900+300*np.sin(2*np.pi*1.3*t))*t)*np.sin(np.pi*t/1.6)
    return 0.4*x/np.abs(x).max()
def hollow():
    one=int(0.6*SR); t=np.arange(one)/SR
    s=(np.sin(2*np.pi*140*t)+0.6*np.sin(2*np.pi*310*t))*env(one,0.001,0.18)
    out=np.zeros(int(1.0*SR)+one)
    for o in (0, 0.45): out[int(o*SR):int(o*SR)+one]+=s
    return 0.7*out/np.abs(out).max()
def coughs():
    n=int(3*SR); out=np.zeros(n)
    for tt in (0.3, 1.2, 1.5, 2.3):
        m=int(0.25*SR); s=np.convolve(rng.normal(0,1,m),np.ones(60)/60,'same')*env(m,0.01,0.08)
        o=int(tt*SR); out[o:o+m]+=s
    return 0.15*out/np.abs(out).max()
def thump(): return knock(1,0.5,0.8)
SFX = dict(knock=lambda: knock(), soft_knock=soft_knock, bang=bang, bells=lambda: bells(), bells_slow=lambda: bells(True, fade_out=False),
           bells_fade=lambda: bells(False, fade_out=True), steps=lambda: steps(), boots=lambda: steps(7, True), engines=lambda: engines(),
           engines_far=lambda: engines(True), drone=drone_drop, scrape=scrape, hollow=hollow, coughs=coughs, thump=thump)
def fx(x, kind):
    if not kind: return x
    if kind == "radio":
        f = subprocess.run(["sox","-t","f32","-r",str(SR),"-c","1","-","-t","f32","-","highpass","500","lowpass","3000","overdrive","8","gain","-4"],input=x.astype(np.float32).tobytes(),capture_output=True).stdout
        y = np.frombuffer(f,np.float32).copy(); y += rng.normal(0,0.012,len(y)); return y
    if kind == "far":
        f = subprocess.run(["sox","-t","f32","-r",str(SR),"-c","1","-","-t","f32","-","highpass","400","lowpass","2500","reverb","70","gain","-8"],input=x.astype(np.float32).tobytes(),capture_output=True).stdout
        return np.frombuffer(f,np.float32).copy()
    if kind == "murmur":
        f = subprocess.run(["sox","-t","f32","-r",str(SR),"-c","1","-","-t","f32","-","lowpass","900","gain","-14"],input=x.astype(np.float32).tobytes(),capture_output=True).stdout
        return np.frombuffer(f,np.float32).copy()
    return x
def srt_t(t):
    ms=int(round(t*1000)); return f"{ms//3600000:02d}:{ms//60000%60:02d}:{ms//1000%60:02d},{ms%1000:03d}"
timeline=[]; subs=[]; cursor=0.0; shot_files=[]
GAP=0.22
for si, sh in enumerate(spec["shots"]):
    pre = sh.get("pre", 0.35); parts=[]; t = pre
    for name_ in sh.get("sfx", []):
        s = SFX[name_](); parts.append((t, s, None)); t += len(s)/SR*sh.get("sfx_overlap", 0.85)
    for sg in sh.get("segs", []):
        a = load(sg["a"]); s0=max(0,int((sg["s"]-0.06)*SR)); s1=min(len(a),int((sg["e"]+0.12)*SR))
        y = fx(a[s0:s1], sg.get("fx")); y = y.copy(); fl=int(0.02*SR); y[:fl]*=np.linspace(0,1,fl); y[-fl:]*=np.linspace(1,0,fl)
        if sg.get("gap") is not None: t += sg["gap"]
        parts.append((t, y, sg)); 
        if sg.get("en"): subs.append((cursor+t+0.06, cursor+t+len(y)/SR-0.1, sg["en"], sg.get("tr","")))
        t += len(y)/SR + GAP
    for name_ in sh.get("sfx_after", []):
        s_ = SFX[name_](); parts.append((t, s_, None)); t += len(s_)/SR*0.7
    dur = max(sh.get("min", 2.6), t - GAP + sh.get("post", 0.45) + sh.get("hold", 0))
    dur = round(dur*30)/30
    for (o, y, _) in parts: timeline.append((cursor+o, y, sh.get("gain",1.0)))
    # video
    move = sh.get("move", ["in","out","up","in","down"][si % 5]); n=int(round(dur*30))
    zmax = 1+min(0.025*dur, 0.10)
    if move=="in": z=f"1+{zmax-1:.4f}*on/{n}"; x="iw/2-(iw/zoom/2)"; y="ih/2-(ih/zoom/2)"
    elif move=="out": z=f"{zmax:.4f}-{zmax-1:.4f}*on/{n}"; x="iw/2-(iw/zoom/2)"; y="ih/2-(ih/zoom/2)"
    elif move=="up": z="1.08"; x="iw/2-(iw/zoom/2)"; y=f"(ih-ih/zoom)*(1-on/{n})"
    else: z="1.08"; x="iw/2-(iw/zoom/2)"; y=f"(ih-ih/zoom)*(on/{n})"
    vf=f"scale=2160:3840:force_original_aspect_ratio=increase:flags=lanczos,crop=2160:3840,zoompan=z='{z}':x='{x}':y='{y}':d={n}:s=1080x1920:fps=30,setsar=1"
    if si==0: vf+=",fade=t=in:st=0:d=0.3"
    if si==len(spec["shots"])-1: vf+=f",fade=t=out:st={dur-0.45:.2f}:d=0.45"
    sf=f"{tmp}/s{si:02d}.mp4"
    subprocess.run(["ffmpeg","-v","error","-y","-loop","1","-framerate","30","-i",sh["img"],"-vf",vf,"-frames:v",str(n),"-c:v","libx264","-preset","veryfast","-crf","20","-pix_fmt","yuv420p",sf],check=True)
    shot_files.append(sf); cursor += dur
total=cursor; mix=np.zeros(int(total*SR)+SR)
for o,y,g in timeline:
    s=int(o*SR); e=min(len(mix), s+len(y)); mix[s:e]+=y[:e-s]*g
mix=mix[:int(total*SR)]
peak=np.abs(mix).max()
if peak>0.98: mix*=0.98/peak
open(f"{tmp}/a.f32","wb").write(mix.astype(np.float32).tobytes())
with open(f"{tmp}/list.txt","w") as f:
    for s in shot_files: f.write(f"file '{s}'\n")
out=f"{od}/{name}.mp4"
subprocess.run(["ffmpeg","-v","error","-y","-f","concat","-safe","0","-i",f"{tmp}/list.txt","-f","f32le","-ar",str(SR),"-ac","1","-i",f"{tmp}/a.f32",
  "-map","0:v","-map","1:a","-c:v","copy","-af","loudnorm=I=-16:TP=-1.5:LRA=11,aresample=48000","-ac","2","-c:a","aac","-b:a","160k",
  "-color_primaries","bt709","-color_trc","bt709","-colorspace","bt709","-movflags","+faststart","-shortest",out],check=True)
for lang,k in (("en",2),("tr",3)):
    with open(f"{od}/{name}_{lang}.srt","w") as f:
        for i,s in enumerate(subs,1): f.write(f"{i}\n{srt_t(s[0])} --> {srt_t(max(s[1],s[0]+0.8))}\n{s[k]}\n\n")
print(name, round(total,2))
