"""Original SFX synthesizer for FIGULEXORA (no samples, no licenses required).
Writes 16-bit mono WAV @ 22050 Hz, short clips (< 100 KB).
"""
import math, struct, wave, os

SR = 22050
OUT = r"D:\FIGURIXORA\assets\audio\sfx"
os.makedirs(OUT, exist_ok=True)

def write(name, samples, sr=SR):
    peak = max(1e-6, max(abs(s) for s in samples))
    norm = min(1.0, 0.85 / peak)
    frames = b"".join(struct.pack("<h", int(max(-32768, min(32767, s * norm * 32767)))) for s in samples)
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(sr)
        w.writeframes(frames)
    print("wrote", name + ".wav", len(samples), "samples")

def env(t, attack, decay, sustain, release, total):
    if t < attack: return t / attack
    if t < attack + decay: return 1.0 - (1.0 - sustain) * (t - attack) / decay
    if t < total - release: return sustain
    return sustain * max(0.0, (total - t) / release)

def tone(freq, dur, amp=0.8, wave_type="sine", attack=0.008, decay=0.05, sustain=0.75, release=0.12):
    n = int(dur * SR)
    out = []
    for i in range(n):
        t = i / SR
        if wave_type == "sine": s = math.sin(2 * math.pi * freq * t)
        elif wave_type == "triangle": s = 2 * abs(2 * ((freq * t) % 1.0) - 1.0) - 1.0
        elif wave_type == "square": s = 1.0 if (freq * t) % 1.0 < 0.5 else -1.0
        elif wave_type == "saw": s = 2 * ((freq * t) % 1.0) - 1.0
        else: s = math.sin(2 * math.pi * freq * t)
        out.append(amp * env(t, attack, decay, sustain, release, dur) * s)
    return out

def sweep(f0, f1, dur, amp=0.8, wave_type="sine"):
    n = int(dur * SR)
    out = []
    for i in range(n):
        t = i / SR
        f = f0 + (f1 - f0) * (t / dur)
        phase = 2 * math.pi * (f0 * t + (f1 - f0) * t * t / (2 * dur))
        s = math.sin(phase) if wave_type == "sine" else math.sin(phase)
        out.append(amp * env(t, 0.01, 0.05, 0.8, 0.1, dur) * s)
    return out

def seq(parts, gap=0.03):
    out = []
    for p in parts:
        out.extend(p)
        out.extend([0.0] * int(gap * SR))
    return out

def mix(*tracks):
    n = max(len(t) for t in tracks)
    out = [0.0] * n
    for t in tracks:
        for i, s in enumerate(t):
            out[i] += s
    return [s / max(1, len(tracks)) for s in out]

# UI — click: short high tick
write("click", tone(1900, 0.05, 0.7, "sine", 0.002, 0.01, 0.3, 0.02))
# UI — open panel: soft pop + glide
write("open", sweep(420, 760, 0.16, 0.7))
# UI — close
write("close", sweep(760, 420, 0.14, 0.6))
# UI — confirm / select chime
write("select", seq([tone(880, 0.08, 0.7, "sine"), tone(1320, 0.14, 0.6, "sine")], 0.02))
# Correct — bright major arpeggio (C5 E5 G5 C6)
write("correct", seq([tone(523, 0.09, 0.75, "triangle"), tone(659, 0.09, 0.75, "triangle"),
                      tone(784, 0.09, 0.75, "triangle"), tone(1046, 0.24, 0.8, "sine")], 0.015))
# Wrong — low soft buzz (informative, not punishing)
write("wrong", seq([tone(196, 0.10, 0.6, "square"), tone(165, 0.22, 0.55, "square")], 0.02))
# Unlock — rising gliss + shimmer
write("unlock", mix(sweep(520, 1560, 0.4, 0.6), seq([tone(1560, 0.18, 0.4, "sine")], 0.0)))
# Star / reward — two-note sparkle
write("star", seq([tone(1568, 0.12, 0.7, "sine"), tone(2093, 0.22, 0.7, "sine")], 0.05))
# Screen transition — filtered swoosh
write("transition", sweep(240, 950, 0.24, 0.5))
# Mission complete — short fanfare
write("complete", seq([tone(392, 0.16, 0.75, "triangle"), tone(523, 0.16, 0.75, "triangle"),
                       tone(659, 0.16, 0.75, "triangle"), tone(784, 0.4, 0.8, "sine")], 0.03))
print("done")
