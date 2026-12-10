"""Original sound design for Peyvistan, synthesized from scratch (no samples).

Instruments: a Karplus-Strong plucked string (tembûr-like), bells, and a daf
(frame drum: low skin thump + ring jingles). Melodic material uses maqam Kurd
on D, so the letter chain climbs a Kurdish scale.

    python3 tools/audio/synth.py      # writes assets/audio/sfx/*.wav and bgm/*.mp3
"""
import subprocess
import wave
from pathlib import Path

import numpy as np
from scipy.signal import butter, fftconvolve, sosfilt

SR = 44100
ROOT = Path(__file__).resolve().parents[2]
SFX = ROOT / "assets/audio/sfx"
BGM = ROOT / "assets/audio/bgm"
rng = np.random.default_rng(7)

KURD = [293.66, 311.13, 349.23, 392.00, 440.00, 466.16, 523.25, 587.33]  # D Eb F G A Bb C D
HIJAZ = [293.66, 311.13, 369.99, 392.00, 440.00, 466.16, 523.25, 587.33]  # D Eb F# G A Bb C D


def _qt(semis):  # quarter-tone aware degree above D
    return 293.66 * 2 ** (semis / 12)


BAYATI = [_qt(s) for s in (0, 1.5, 3, 5, 7, 8, 10, 12)]  # D E-half-flat F G A Bb C D
RAST = [_qt(s) for s in (0, 2, 3.5, 5, 7, 9, 10.5, 12)]  # D E F-half-sharp G A B C-half-sharp D
NAHAWAND = [_qt(s) for s in (0, 2, 3, 5, 7, 8, 10, 12)]  # D E F G A Bb C D (Kurdish minor)
SABA = [_qt(s) for s in (0, 1.5, 3, 4, 7, 8, 10, 12)]  # D E-half-flat F Gb A Bb C D


def t(d):
    return np.arange(int(SR * d)) / SR


def env(n, a=0.005, decay=6.0):
    x = np.arange(n) / SR
    e = np.exp(-x * decay)
    na = max(1, int(a * SR))
    e[:na] *= np.linspace(0, 1, na)
    return e


def pluck(f, dur=0.7, bright=0.6, decay=0.996):
    n = int(SR * dur)
    p = max(2, int(SR / f))
    buf = rng.uniform(-1, 1, p)
    # soften the excitation for a warmer, nylon-ish attack
    buf = np.convolve(buf, np.ones(3) / 3, "same") * bright + buf * (1 - bright) * 0.3
    out = np.empty(n)
    b = buf.copy()
    for i in range(n):
        j = i % p
        out[i] = b[j]
        b[j] = decay * 0.5 * (b[j] + b[(j + 1) % p])
    out += 0.25 * np.sin(2 * np.pi * f * 2 * t(dur)) * env(n, decay=9)  # sympathetic octave
    return out * env(n, a=0.002, decay=2.2)


def bell(f, dur=1.2, decay=4.0):
    x = t(dur)
    parts = [(1, 1.0), (2.76, 0.45), (5.4, 0.25), (8.93, 0.12)]
    s = sum(a * np.sin(2 * np.pi * f * r * x) * np.exp(-x * decay * (1 + r * 0.25)) for r, a in parts)
    return s * env(len(x), a=0.002, decay=0.5)


def noise(d):
    return rng.uniform(-1, 1, int(SR * d))


def bp(x, lo, hi, order=2):
    return sosfilt(butter(order, [lo, hi], "band", fs=SR, output="sos"), x)


def lp(x, hi, order=2):
    return sosfilt(butter(order, hi, "low", fs=SR, output="sos"), x)


def hp(x, lo, order=2):
    return sosfilt(butter(order, lo, "high", fs=SR, output="sos"), x)


def daf(dur=0.6, low=1.0, jingle=0.5, f0=95):
    x = t(dur)
    f = f0 + 70 * np.exp(-x * 30)
    thump = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-x * 9) * low
    jing = hp(noise(dur), 5000) * np.exp(-x * 14) * jingle
    ring = sum(np.sin(2 * np.pi * fr * x) for fr in (6200, 7400, 8900)) * np.exp(-x * 11) * jingle * 0.15
    slap = bp(noise(dur), 800, 2500) * np.exp(-x * 60) * 0.4
    return thump + jing + ring + slap


def sweep(f0, f1, d, shape=np.sin):
    x = t(d)
    f = np.geomspace(f0, f1, len(x))
    return shape(2 * np.pi * np.cumsum(f) / SR)


def reverb(x, size=1.4, mix=0.25):
    n = int(SR * size)
    ir = rng.standard_normal(n) * np.exp(-np.arange(n) / SR * (6.0 / size))
    ir = lp(ir, 6000)
    wet = np.zeros(len(x) + n)
    c = fftconvolve(x, ir)[: len(x) + n]
    wet[: len(c)] = c
    wet /= np.max(np.abs(wet)) + 1e-9
    dry = np.concatenate([x, np.zeros(n)])
    return dry * (1 - mix) + wet * mix * np.max(np.abs(x))


def place(track, clip, at):
    i = int(at * SR)
    end = min(len(track), i + len(clip))
    track[i:end] += clip[: end - i]


def trim(x, thresh=1e-4):
    idx = np.where(np.abs(x) > thresh)[0]
    return x[: idx[-1] + 1] if len(idx) else x


def norm(x, peak=0.85):
    x = x - np.mean(x)
    m = np.max(np.abs(x)) + 1e-9
    return x / m * peak


def fade(x, ms=8):
    n = min(len(x) // 2, int(SR * ms / 1000))
    x[-n:] *= np.linspace(1, 0, n)
    return x


def write_wav(name, x, peak=0.85):
    x = fade(norm(trim(x), peak))
    data = (np.clip(x, -1, 1) * 32767).astype(np.int16)
    with wave.open(str(SFX / f"{name}.wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())


def mix_len(d):
    return np.zeros(int(SR * d))


# ------------------------------------------------------------------ sfx
def build_sfx():
    SFX.mkdir(parents=True, exist_ok=True)
    # Tap and letter notes are heard hundreds of times: pure, rounded tones with no noise
    # burst and no bright overtones (players found the plucked/bell versions harsh).
    x = t(0.09)
    write_wav("tap", lp(np.sin(2 * np.pi * 660 * x) * np.exp(-x * 55) * env(len(x), a=0.004, decay=0), 2500), 0.35)

    for i, f in enumerate(KURD):
        x = t(0.7)
        s = (np.sin(2 * np.pi * f * x) + 0.25 * np.sin(2 * np.pi * f * 2 * x) * np.exp(-x * 6)) * env(len(x), a=0.008, decay=5.5)
        write_wav(f"letter_{i + 1}", lp(reverb(s, 0.6, 0.12), 3000), 0.45)

    s = mix_len(0.4)
    place(s, pluck(KURD[3], 0.35), 0)
    place(s, pluck(KURD[1], 0.35), 0.07)
    write_wav("deselect", s, 0.45)

    s = mix_len(1.4)
    for k, f in enumerate([KURD[0] * 2, KURD[2] * 2, KURD[4] * 2, KURD[7] * 2]):
        place(s, pluck(f, 0.9), k * 0.075)
    place(s, 0.5 * bell(KURD[7] * 4, 1.0), 0.3)
    place(s, 0.5 * daf(0.5, 0.7, 0.6), 0)
    write_wav("word_success", reverb(s, 1.0, 0.2))

    s = mix_len(1.2)
    place(s, bell(KURD[4] * 4, 1.0), 0)
    place(s, bell(KURD[7] * 4, 1.0), 0.11)
    place(s, 0.4 * hp(noise(0.6), 6000) * np.exp(-t(0.6) * 8), 0.05)
    write_wav("bonus_word", reverb(s, 1.0, 0.25), 0.75)

    s = mix_len(0.45)
    place(s, daf(0.25, 1.0, 0.0, f0=70), 0)
    place(s, daf(0.25, 0.8, 0.0, f0=62), 0.12)
    x2 = t(0.3)
    place(s, 0.25 * lp(np.sign(np.sin(2 * np.pi * 110 * x2)) * np.exp(-x2 * 10), 900), 0.0)
    write_wav("invalid", s, 0.6)

    s = mix_len(0.35)
    for k in range(2):
        xk = t(0.1)
        place(s, bp(noise(0.1), 300, 1200) * np.exp(-xk * 50) + 0.6 * np.sin(2 * np.pi * 220 * xk) * np.exp(-xk * 40), k * 0.12)
    write_wav("already", s, 0.5)

    s = mix_len(0.7)
    w = bp(noise(0.6), 600, 3000) * np.sin(np.linspace(0, np.pi, int(SR * 0.6))) ** 2
    place(s, 0.6 * w, 0)
    for k, i in enumerate([7, 4, 6, 2, 5, 0]):
        place(s, 0.35 * pluck(KURD[i] * 2, 0.3), 0.05 + k * 0.06)
    write_wav("shuffle", s, 0.6)

    s = mix_len(1.6)
    for k, i in enumerate([0, 2, 4, 6, 7]):
        place(s, 0.7 * bell(KURD[i] * 4, 0.9, 5), k * 0.07)
    place(s, 0.3 * hp(noise(1.0), 7000) * np.exp(-t(1.0) * 4), 0)
    write_wav("hint", reverb(s, 1.2, 0.3), 0.7)

    s = mix_len(0.9)
    place(s, daf(0.6, 1.0, 0.2, f0=55), 0.0)
    xc = t(0.25)
    place(s, 0.8 * hp(noise(0.25), 1500) * np.exp(-xc * 25), 0.0)
    place(s, 0.4 * bp(noise(0.4), 2000, 6000) * np.exp(-t(0.4) * 12), 0.05)
    write_wav("hammer", s, 0.85)

    s = mix_len(0.9)
    place(s, bell(1567.98, 0.9, 5), 0)
    place(s, 0.5 * bell(2349.3, 0.7, 6), 0.04)
    write_wav("star", reverb(s, 0.6, 0.15), 0.6)

    s = mix_len(0.6)
    place(s, bell(1975.5, 0.4, 9), 0)
    place(s, bell(2637.0, 0.5, 8), 0.07)
    write_wav("coin", s, 0.55)

    # level complete: daf groove + rising tembûr phrase
    s = mix_len(3.0)
    beats = [(0.0, 1.0, 0.3), (0.3, 0.4, 0.7), (0.45, 0.4, 0.7), (0.6, 1.0, 0.3), (0.9, 0.5, 0.8), (1.2, 1.0, 0.5)]
    for at, lo, ji in beats:
        place(s, 0.6 * daf(0.5, lo, ji), at)
    melody = [(0, 0.0), (2, 0.15), (4, 0.3), (3, 0.45), (4, 0.6), (5, 0.75), (7, 0.9)]
    for i, at in melody:
        place(s, pluck(KURD[i] * 2, 1.2 if i == 7 else 0.6), at)
    place(s, 0.6 * bell(KURD[7] * 4, 1.6, 2.5), 0.9)
    place(s, 0.4 * bell(KURD[4] * 4, 1.6, 2.5), 0.92)
    write_wav("level_complete", reverb(s, 1.5, 0.25), 0.85)

    s = mix_len(2.8)
    for k in range(10):
        place(s, 0.25 * daf(0.2, 0.2, 0.9), k * 0.05)
    place(s, 0.8 * daf(0.8, 1.0, 0.6), 0.55)
    for k, i in enumerate([0, 2, 4, 7]):
        place(s, pluck(KURD[i] * 2, 1.5), 0.55 + k * 0.1)
        place(s, 0.6 * bell(KURD[i] * 4, 1.6, 2.5), 0.55 + k * 0.1)
    write_wav("phase_unlock", reverb(s, 1.8, 0.3), 0.85)

    s = mix_len(1.8)
    creak = bp(noise(0.5), 300, 900) * (0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 34 * t(0.5)))) * np.linspace(0.2, 1, int(SR * 0.5))
    place(s, 0.5 * creak, 0)
    place(s, 0.7 * daf(0.4, 0.6, 0.2, f0=80), 0.5)
    for k in range(8):
        place(s, 0.45 * bell(KURD[k % 8] * 4 * (1 + (k // 8)), 0.8, 6), 0.55 + k * 0.05)
    write_wav("chest_open", reverb(s, 1.4, 0.25), 0.8)

    s = mix_len(0.7)
    for k, (a, b) in enumerate([(2800, 4200), (3200, 4600), (2600, 4000)]):
        d = 0.09
        c = sweep(a, b, d) * np.sin(np.linspace(0, np.pi, int(SR * d)))
        place(s, c, k * 0.13)
    write_wav("bird", s, 0.45)

    d = 0.5
    w = bp(noise(d), 400, 2500) * np.sin(np.linspace(0, np.pi, int(SR * d))) ** 3
    write_wav("whoosh", w, 0.5)

    x = t(0.18)
    write_wav("popup", sweep(300, 900, 0.18) * np.exp(-x * 18) + 0.3 * bell(1318.5, 0.18, 20), 0.5)


# ------------------------------------------------------------------ music
def drone(f, dur):
    x = t(dur)
    s = sum(np.sin(2 * np.pi * f * k * x + k) / k ** 1.3 for k in range(1, 9))
    s *= 0.8 + 0.2 * np.sin(2 * np.pi * 0.07 * x)
    return lp(s, 1200)


def music(scale, bpm, seed, name, dur=72.0, pad_root=73.42):
    r = np.random.default_rng(seed)
    out = np.zeros(int(SR * dur))
    out += 0.12 * drone(pad_root, dur) + 0.07 * drone(pad_root * 1.5, dur)
    beat = 60 / bpm
    bars = int(dur / (beat * 4))
    deg = 0
    motif = []
    for b in range(bars):
        bar_t = b * 4 * beat
        # soft daf: dum . tek tek
        if b % 2 == 0 or b > 4:
            place(out, 0.18 * daf(0.5, 0.9, 0.1), bar_t)
            place(out, 0.08 * daf(0.3, 0.2, 0.6), bar_t + 2 * beat)
            place(out, 0.06 * daf(0.3, 0.2, 0.6), bar_t + 3 * beat)
        if b % 4 == 0:
            motif = []
            for _ in range(r.integers(3, 6)):
                deg = int(np.clip(deg + r.choice([-2, -1, 1, 1, 2]), 0, 7))
                motif.append((deg, float(r.choice([0.5, 1, 1, 1.5]))))
        pos = 0.0
        for dg, ln in motif:
            if pos >= 4:
                break
            if r.random() < 0.85:
                vel = 0.25 if b % 4 < 2 else 0.2
                place(out, vel * pluck(scale[dg], min(2.0, ln * beat * 2)), bar_t + pos * beat)
            pos += ln
        if b % 8 == 7:
            place(out, 0.08 * bell(scale[0] * 4, 2.5, 1.5), bar_t + 2 * beat)
    out = reverb(out, 2.2, 0.35)[: len(out)]
    # seamless loop: crossfade tail into head
    xf = int(SR * 3)
    out[:xf] = out[:xf] * np.linspace(0, 1, xf) + out[-xf:] * np.linspace(1, 0, xf)
    out = out[:-xf]
    write_mp3(name, out)


def write_mp3(name, out, kbps=72):
    """Loop-ready stereo mp3 at a small bitrate (music is soft background, 72 kbps is plenty)."""
    # Same loudness for every track (RMS -18 dBFS), peaks soft-limited, so switching
    # tracks never jumps in volume.
    out = out - np.mean(out)
    out *= 10 ** (-18 / 20) / (np.sqrt(np.mean(out ** 2)) + 1e-9)
    out = np.where(np.abs(out) > 0.7, np.sign(out) * (0.7 + 0.25 * np.tanh((np.abs(out) - 0.7) / 0.25)), out)
    st = np.stack([out, np.roll(out, int(SR * 0.012))], axis=1)  # tiny stereo width
    raw = (st * 32767).astype(np.int16).tobytes()
    BGM.mkdir(parents=True, exist_ok=True)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", "-",
                    "-b:a", f"{kbps}k", str(BGM / f"{name}.mp3")], input=raw, check=True)


# ------------------------------------------------------------------ more instruments
def ney(f, dur, vib=5.2):
    """Breathy end-blown reed flute: soft attack, delayed vibrato, breath noise."""
    x = t(dur)
    depth = 0.006 * np.clip((x - 0.25) / 0.4, 0, 1)
    ph = 2 * np.pi * np.cumsum(f * (1 + depth * np.sin(2 * np.pi * vib * x))) / SR
    tone = np.sin(ph) + 0.18 * np.sin(2 * ph) + 0.06 * np.sin(3 * ph)
    breath = bp(noise(dur), f * 1.5, min(f * 6, 9000)) * 0.35
    a = np.clip(x / 0.12, 0, 1)
    rel = np.clip((dur - x) / 0.25, 0, 1)
    return (tone + breath) * a * rel * (0.85 + 0.15 * np.sin(2 * np.pi * 0.6 * x))


def zurna(f, dur):
    """Bright double-reed shawm: odd-rich harmonics, quick vibrato, nasal formant."""
    x = t(dur)
    ph = 2 * np.pi * np.cumsum(f * (1 + 0.004 * np.sin(2 * np.pi * 6.5 * x))) / SR
    tone = sum(np.sin(k * ph) / k ** (0.9 if k % 2 else 1.4) for k in range(1, 12))
    tone = bp(tone, 500, 4200) + 0.3 * tone
    a = np.clip(x / 0.03, 0, 1)
    rel = np.clip((dur - x) / 0.08, 0, 1)
    return tone * a * rel * 0.45


def wind(dur):
    x = t(dur)
    w = lp(noise(dur), 700) * (0.6 + 0.4 * np.sin(2 * np.pi * 0.05 * x + 1.3)) * (0.7 + 0.3 * np.sin(2 * np.pi * 0.13 * x))
    return w


def chirp():
    s = mix_len(0.6)
    base = rng.uniform(2400, 3600)
    for k in range(int(rng.integers(2, 5))):
        d = rng.uniform(0.05, 0.1)
        c = sweep(base, base * rng.uniform(1.2, 1.6), d) * np.sin(np.linspace(0, np.pi, int(SR * d)))
        place(s, c, k * rng.uniform(0.08, 0.13))
    return s


def compose(name, scale, bpm, seed, lead="pluck", dur=64.0, daf_style="soft", extras=(), lead_vol=0.25,
            pad_root=73.42, bells=False, density=0.85, octave=1.0):
    """One loop-ready background track. lead: pluck (tembûr), ney or zurna.
    daf_style: none / soft / govend (dance groove: dum . tek tek dum tek . .)."""
    r = np.random.default_rng(seed)
    out = np.zeros(int(SR * dur))
    out += 0.11 * drone(pad_root, dur) + 0.06 * drone(pad_root * 1.5, dur)
    beat = 60 / bpm
    bars = int(dur / (beat * 4))
    deg, motif = 0, []
    for b in range(bars):
        bar_t = b * 4 * beat
        if daf_style == "soft" and (b % 2 == 0 or b > 4):
            place(out, 0.16 * daf(0.5, 0.9, 0.1), bar_t)
            place(out, 0.07 * daf(0.3, 0.2, 0.6), bar_t + 2 * beat)
        elif daf_style == "govend" and b >= 1:
            for at, lo, ji, v in ((0, 1.0, 0.2, 0.22), (1.5, 0.2, 0.7, 0.1), (2, 0.2, 0.7, 0.12), (2.5, 0.9, 0.2, 0.16),
                                  (3, 0.2, 0.8, 0.12)):
                place(out, v * daf(0.4, lo, ji), bar_t + at * beat)
        if b % 4 == 0:
            motif = []
            for _ in range(r.integers(3, 7)):
                deg = int(np.clip(deg + r.choice([-2, -1, -1, 1, 1, 2]), 0, 7))
                motif.append((deg, float(r.choice([0.5, 0.5, 1, 1, 1.5, 2] if lead != "ney" else [1, 1.5, 2, 3]))))
        pos = 0.0
        for dg, ln in motif:
            if pos >= 4:
                break
            if r.random() < density:
                f = scale[dg] * octave
                at = bar_t + pos * beat
                v = lead_vol * (1.0 if b % 4 < 2 else 0.82)
                if lead == "ney":
                    place(out, v * ney(f, min(3.5, ln * beat * 1.1)), at)
                elif lead == "zurna":
                    place(out, v * zurna(f * 2, min(1.6, ln * beat * 0.95)), at)
                else:
                    place(out, v * pluck(f, min(2.0, ln * beat * 2)), at)
            pos += ln
        if lead == "zurna" or daf_style == "govend":  # tembûr ostinato under the melody
            for k, dg in enumerate((0, 0, 4, 3) if b % 2 == 0 else (0, 2, 3, 4)):
                place(out, 0.1 * pluck(scale[dg], beat * 1.5), bar_t + k * beat)
        if bells and b % 2 == 1:
            place(out, 0.07 * bell(scale[int(r.integers(0, 8))] * 4, 2.2, 1.8), bar_t + float(r.choice([0.5, 1.5, 2.5])) * beat)
        if b % 8 == 7:
            place(out, 0.07 * bell(scale[0] * 4, 2.5, 1.5), bar_t + 2 * beat)
    if "wind" in extras:
        out += 0.05 * wind(dur)
    if "birds" in extras:
        for at in np.sort(r.uniform(1, dur - 2, int(dur / 5))):
            place(out, 0.05 * chirp(), float(at))
    out = reverb(out, 2.4, 0.33)[: len(out)]
    xf = int(SR * 3)  # seamless loop: crossfade tail into head
    out[:xf] = out[:xf] * np.linspace(0, 1, xf) + out[-xf:] * np.linspace(1, 0, xf)
    write_mp3(name, out[:-xf])


# Track id -> how it is made. Ids must match AudioService.tracks in the app.
TRACKS = {
    "ambient_1": lambda: music(KURD, 84, 11, "ambient_1"),  # Keleh / Citadel (landmarks)
    "ambient_2": lambda: music(HIJAZ, 72, 23, "ambient_2"),  # Karwan / Caravan (landmarks)
    "mountain": lambda: compose("mountain", BAYATI, 58, 31, lead="ney", daf_style="none", extras=("wind",),
                                lead_vol=0.22, density=0.75),  # nature
    "meadow": lambda: compose("meadow", NAHAWAND, 76, 41, lead="pluck", daf_style="soft", extras=("birds",),
                              bells=True, octave=2.0, lead_vol=0.2),  # wildlife
    "govend": lambda: compose("govend", KURD, 104, 53, lead="pluck", daf_style="govend", lead_vol=0.22,
                              octave=2.0),  # music & dance
    "festival": lambda: compose("festival", RAST, 96, 67, lead="zurna", daf_style="govend", lead_vol=0.13,
                                density=0.8),  # culture & food
    "poet": lambda: compose("poet", SABA, 62, 79, lead="pluck", daf_style="none", bells=True, lead_vol=0.2,
                            octave=2.0, density=0.7),  # poets & books
}


if __name__ == "__main__":
    import sys

    only = sys.argv[1:]  # e.g. `synth.py music` or `synth.py govend poet`
    if not only:
        build_sfx()
        print("sfx done")
    names = [n for n in TRACKS if not only or "music" in only or n in only]
    for n in names:
        TRACKS[n]()
        print(f"bgm {n} done")
