"""Writes assets/dark-maze.wav, the game's own music. Original, so nothing to license.
It loops without a seam: everything that runs past the end wraps to the start."""
import math, random, struct, wave, os

RATE, SECONDS = 22050, 48
N = RATE * SECONDS
mix = [0.0] * N
rng = random.Random(7)


def whole(f):
    """The nearest pitch that fits the loop a whole number of times."""
    return round(f * SECONDS) / SECONDS


# Low drone: two notes slightly out of tune, so they beat against each other.
for f, loud, swell in ((55.0, 0.20, 3), (55.5, 0.14, 4), (82.4, 0.07, 2), (77.8, 0.06, 5), (110.3, 0.04, 6)):
    f = whole(f)
    for i in range(N):
        t = i / RATE
        level = 0.65 + 0.35 * math.sin(2 * math.pi * swell * t / SECONDS)
        mix[i] += loud * level * math.sin(2 * math.pi * f * t)


def note(start, f, loud, length, partials):
    first = int(start * RATE)
    for i in range(int(length * RATE)):
        t = i / RATE
        fade = min(1.0, t / 0.01) * math.exp(-3.5 * t / length) * min(1.0, (length - t) / 0.2)
        v = sum(a * math.sin(2 * math.pi * f * m * t) for m, a in partials)
        mix[(first + i) % N] += loud * fade * v


# A broken music box in A minor, with a flat fifth, and two echoes of each note.
BOX = ((1, 1.0), (2.76, 0.35), (5.4, 0.12))
A4, C5, E5, EB5, F5, B4, GS4 = 440, 523.25, 659.25, 622.25, 698.46, 493.88, 415.3
tune = [(2, E5), (3.5, C5), (5, A4), (7.5, EB5), (12, E5), (13.5, F5), (15, E5), (17.5, B4),
        (26, E5), (27.5, C5), (29, A4), (31.5, GS4), (37, F5), (40, EB5), (43.5, A4)]
for when, f in tune:
    for echo, loud in enumerate((0.11, 0.05, 0.022)):
        note(when + echo * 0.62 + rng.uniform(-0.04, 0.04), f * (1 - 0.004 * echo), loud, 2.6, BOX)

# Deep bells.
for when in (0.0, 21.0, 34.0):
    note(when, 65.4, 0.22, 9.0, ((1, 1.0), (2.0, 0.5), (2.4, 0.4), (3.01, 0.25), (4.2, 0.15)))

# Wind that rises and falls.
low = 0.0
for i in range(N):
    low += 0.04 * (rng.uniform(-1, 1) - low)
    gust = math.sin(math.pi * 4 * i / N) ** 2
    edge = min(1.0, i / RATE, (N - i) / RATE)
    mix[i] += low * (0.10 + 0.45 * gust) * edge

top = max(abs(v) for v in mix)
here = os.path.dirname(os.path.abspath(__file__))
with wave.open(os.path.join(here, "..", "assets", "dark-maze.wav"), "wb") as out:
    out.setnchannels(1)
    out.setsampwidth(2)
    out.setframerate(RATE)
    out.writeframes(b"".join(struct.pack("<h", int(v / top * 26000)) for v in mix))
print("wrote assets/dark-maze.wav")
