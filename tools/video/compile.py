import json, re, sys
import os; exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'days.py')).read())
REF = {'K':'4128ee88-72b4-4db9-83ca-48eabfa70eaf','S':'43dc0d9d-35fc-4977-a74d-c5896cb5f475','D':'73964436-a5be-4249-b5ff-0075e4521ef6',
       'J':'9b92c971-fc2b-4a89-aba8-2f5675e23c80','BUNK':'1768277d-bc0f-4a19-a760-00139f1857e0','ST':'e20eac58-f645-4ddd-9302-3e708d5dcf8f',
       'STG':'ac6adbb3-003d-4c23-9b62-d01da6634cff','JU':'5574bef8-08b2-42b8-bbdc-67e91de4968c','E':'c763672b-b3a7-4c59-87e7-358fbe4eb12f'}
NAMES = {'K':'Kemal','S':'Selin','D':'Defne','J':'Jan','ST':'the masked stranger','STG':'the masked stranger','E':'the boy Emir','JU':'the junkman','M':'Murat','T':'Tayfun','MI':'the little girl'}
VOICE = {'N':'e2a2d2e6-9ed2-59cd-82af-feaa27f8a678','K':'e18664a7-ee4f-5273-acf8-533eb24cd366','S':'7367e919-3069-5a0b-939e-dfb1c0fd91b4',
 'D':'032386ec-491b-5bdc-81ac-49e9a6a2c89d','J':'73a45c18-0c56-4642-a61e-f6b303f8ded1','ST':'1ad38ba4-9cc4-4f2f-9fde-b0fefdf67ae5',
 'E':'0178ef57-ada4-43d9-992b-8d9221045bb4','NO':'563f728c-e249-5a85-97ab-8461e8c09da6','JU':'ca12fd00-218c-5198-b10c-7d36e768c12c',
 'V':'195e386a-cb61-5c1b-a53b-0e2f0669c408','M':'95429266-c0ac-4137-a209-63b8812b0f23','P1':'d603a8cd-3fe1-55e0-9245-617a2589131e',
 'P2':'dc1c0a41-53cd-53af-aec5-ab637840505f','T':'1ffcdbb3-078b-5491-959d-359e3021e917'}
FOLDER='6db315d1-bfbb-4fea-bc16-3d730ca0f62a'
def tts(t):
    t = re.sub(r"\bJan\b", "Jahn", t); t = t.replace("Yılmaz","Yilmaz").replace("Aydın","Aydin")
    return t
def allshots(d):
    out = list(d['shots'])
    for k, v in d['clips'].items(): out += v
    return out
def prompt(d, s):
    chars = [c for c in s['refs'] if c in TOK]
    p = STYLE + " SCENE: " + s['scene']
    for c in dict.fromkeys(chars):
        if c == 'STG': continue
        p += " " + TOK[c] + "."
    if chars:
        who = ", ".join(dict.fromkeys(NAMES[c] for c in chars))
        p += f" Only these people appear: {who}; nobody else. Camera: medium or close shot, the characters are large in the frame and fill most of it, expressive faces clearly visible."
        if 'D' not in chars and any(c in chars for c in 'KSJ'): p += " The teenage daughter is NOT in this scene."
    elif 'silhouette' not in s['scene'] and 'hand' not in s['scene'] and 'arm' not in s['scene']:
        p += " " + NOFAM
    if s.get('inside', True): p += " " + BUNKER
    else: p += " " + OUT
    p += " " + ACT[d['act']]
    return p
def refs_for(s):
    r = [REF[c] for c in s['refs'] if c in REF][:4]
    if s.get('inside', True) and not r: r.append(REF['BUNK'])
    return r
def image_requests(day):
    d = D[day]; reqs = []
    for s in allshots(d):
        if s['scene'].startswith('reuse:'): continue
        reqs.append(dict(id=s['id'], params=dict(model='seedream_5_0_flash', aspect_ratio='9:16', resolution='1k', use_unlim=False, folder_id=FOLDER,
              prompt=prompt(d, s), medias=[dict(value=v, role='image_references') for v in refs_for(s)])))
    return reqs
def turns(day):
    d = D[day]; T = []
    for s in allshots(d):
        for ln in s['lines']:
            o = ln[3] if len(ln) > 3 else {}
            if 'ref' in o: continue
            T.append(dict(spk=ln[0], text=tts(ln[1]), key=o.get('id')))
    return T
def dialogue(day):
    return [dict(text=t['text'], voice_id=VOICE[t['spk']], voice_type='preset') for t in turns(day)]
if __name__ == '__main__':
    tot_img = 0; tot_chr = 0
    for day in range(2, 21):
        n = len(image_requests(day)); c = sum(len(t['text']) for t in turns(day)); tot_img += n; tot_chr += c
        print(day, n, c, len(set(t['spk'] for t in turns(day))))
    print('images', tot_img, 'chars', tot_chr)
