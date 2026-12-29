#!/usr/bin/env python3
"""Synthesizes Echo Scan's own sound effects into sounds/ (no samples used)."""
import math, random, struct, wave
from pathlib import Path

RATE = 44100
OUT = Path(__file__).resolve().parent.parent / "sounds"
random.seed(7)

def lowpass(data, cutoff):
    a = 1 - math.exp(-2 * math.pi * cutoff / RATE)
    y, out = 0.0, []
    for x in data:
        y += a * (x - y)
        out.append(y)
    return out

def noise(seconds):
    return [random.uniform(-1, 1) for _ in range(int(RATE * seconds))]

def save(name, data):
    peak = max(abs(v) for v in data) or 1
    with wave.open(str(OUT / name), "wb") as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(RATE)
        f.writeframes(b"".join(struct.pack("<h", int(v / peak * 28000)) for v in data))
    print("wrote", name)

# A soft boot on stone.
step = lowpass(noise(0.18), 900)
save("footstep.wav", [v * math.exp(-i / (RATE * 0.03)) for i, v in enumerate(step)])

# One breath in, then out.
def breath(seconds, cutoff, level):
    air = lowpass(noise(seconds), cutoff)
    low = lowpass(air, 300)
    return [(a - b) * level * math.sin(math.pi * i / len(air)) ** 2 for i, (a, b) in enumerate(zip(air, low))]

save("breath.wav", breath(0.4, 2600, 0.7) + [0.0] * int(RATE * 0.08) + breath(0.5, 1500, 1.0))

# Heavy stone dragging on stone; loops.
rumble = lowpass(noise(2.0), 260)
grit = lowpass(noise(2.0), 1800)
drag = []
for i, (r, g) in enumerate(zip(rumble, grit)):
    t = i / RATE
    pulse = max(0.0, math.sin(2 * math.pi * 1.5 * t)) ** 0.5
    catch = 1.0 if random.random() < 0.997 else 3.0
    drag.append((r * 3 + g * 0.35 * catch) * (0.15 + 0.85 * pulse))
save("stone_drag.wav", drag)
