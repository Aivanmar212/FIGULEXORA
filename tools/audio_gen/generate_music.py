"""
Generate original, loopable music/ambience for FIGULEXORA (M6).
Original synthesized audio (procedural) — safe to ship; no third-party samples.
Outputs 16-bit mono WAV @ 22050 Hz to assets/audio/music and assets/audio/ambience.
"""
import math, os, struct, wave

SR = 22050

def write_wav(path, samples):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with wave.open(path, "w") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        frames = bytearray()
        for s in samples:
            s = max(-1.0, min(1.0, s))
            frames += struct.pack("<h", int(s * 32767 * 0.45))
        w.writeframes(frames)
    print("wrote", path, len(samples))

def env(t, dur, a=0.02, r=0.08):
    if t < a: return t / a
    if t > dur - r: return max(0.0, (dur - t) / r)
    return 1.0

def tone(freq, t, kind="sine"):
    ph = 2 * math.pi * freq * t
    if kind == "soft": return 0.6*math.sin(ph) + 0.25*math.sin(2*ph) + 0.1*math.sin(3*ph)
    if kind == "pad": return 0.5*math.sin(ph) + 0.3*math.sin(ph*1.002) + 0.2*math.sin(ph*0.998)
    return math.sin(ph)

def loop_fade(samples, fade=2000):
    n = len(samples)
    for i in range(min(fade, n)):
        k = i / float(fade)
        samples[i] = samples[i]*k + samples[n-fade+i]*(1-k)
    return samples[:n-fade] if n > fade else samples

def menu_music(dur=12.0):
    # gentle pentatonic pad
    scale = [261.63, 293.66, 329.63, 392.00, 440.00, 523.25]
    prog = [[0,2,4],[1,3,4],[0,2,3],[0,3,4]]
    out=[]
    steps = int(dur/2.0)
    for i in range(steps):
        chord = prog[i % len(prog)]
        for n in range(int(SR*2.0)):
            t = n/SR
            s = 0.0
            for ci,c in enumerate(chord):
                s += tone(scale[c]*(0.5 if ci==0 else 1.0), t+i*2.0, "pad")*(0.22 if ci==0 else 0.12)
            s += 0.03*math.sin(2*math.pi*scale[0]*0.25*(t+i*2.0))
            out.append(s*env(t,2.0,0.3,0.4))
    return loop_fade(out)

def adventure_music(dur=14.0):
    scale = [220.00,246.94,293.66,329.63,392.00,440.00]
    pat = [0,2,4,3, 0,3,4,2]
    out=[]
    beat = 0.5
    for i,p in enumerate(pat * int(dur/(beat*len(pat))+1)):
        if len(out) >= SR*dur: break
        for n in range(int(SR*beat)):
            t=n/SR
            s = tone(scale[p], t+i*beat, "soft")*0.18
            s += tone(scale[p]*2, t+i*beat, "sine")*0.04
            if i%4==0: s += tone(scale[0]*0.5, t, "sine")*0.08*env(t,beat,0.01,0.2)
            out.append(s*env(t,beat,0.01,0.12))
    return loop_fade(out[:int(SR*dur)])

def mastery_music(dur=10.0):
    scale=[196.0,220.0,261.63,293.66,329.63,392.0]
    out=[]
    for i in range(int(dur*SR)):
        t=i/SR
        s = tone(scale[0]*0.5, t, "pad")*0.12
        s += tone(scale[2], t, "pad")*0.08
        s += tone(scale[4], t, "pad")*0.06* (0.7+0.3*math.sin(2*math.pi*0.2*t))
        if int(t*2)%8 in (0,3,5): s += tone(scale[(int(t*2))%len(scale)]*2, t, "sine")*0.03*env(t%0.5,0.5,0.01,0.2)
        out.append(s*env(t,dur,0.5,0.8))
    return loop_fade(out)

def noise_loop(dur=10.0, color=0.6, lfo=0.15):
    # deterministic pseudo-noise (no random module state surprises)
    out=[]; v=0.0; x=1234567
    for i in range(int(dur*SR)):
        t=i/SR
        x = (1103515245*x + 12345) & 0x7fffffff
        n = (x/0x3fffffff) - 1.0
        v = v*color + n*(1-color)
        mod = 0.6 + 0.4*math.sin(2*math.pi*lfo*t)
        out.append(v*0.22*mod*env(t,dur,0.4,0.6))
    return loop_fade(out)

def river_ambience(dur=12.0):
    base = noise_loop(dur, 0.75, 0.22)
    out=[]
    for i,s in enumerate(base):
        t=i/SR
        s += 0.04*math.sin(2*math.pi*110*t)* (0.5+0.5*math.sin(2*math.pi*0.3*t))
        out.append(s)
    return loop_fade(out)

base = os.path.join("D:/FIGURIXORA", "assets", "audio")
write_wav(os.path.join(base,"music","menu_theme.wav"), menu_music())
write_wav(os.path.join(base,"music","adventure_theme.wav"), adventure_music())
write_wav(os.path.join(base,"music","mastery_theme.wav"), mastery_music())
write_wav(os.path.join(base,"ambience","jungle_ambience.wav"), noise_loop(12.0, 0.55, 0.12))
write_wav(os.path.join(base,"ambience","river_ambience.wav"), river_ambience())
print("done")
