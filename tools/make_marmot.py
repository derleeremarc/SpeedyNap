"""Synthetischer Murmeltier-Warnpfiff (lizenzfrei, komplett generiert).

Vorbild: Alpenmurmeltier-Warnruf - kurze, scharfe Pfiffe (~0.15-0.2 s),
Tonhöhe steigt schnell von ~2.0 auf ~2.6 kHz und fällt wieder ab,
etwas Atemrauschen, mehrere Pfiffe im Abstand von ~0.4-0.6 s, leiser Nachhall.

Aufruf:  python tools/make_marmot.py <ausgabeordner>
Erzeugt marmot_1.wav .. marmot_3.wav (mono, 44.1 kHz).
"""
import sys, os, wave
import numpy as np

SR = 44100
rng = np.random.default_rng(7)


def bandpass_noise(n, center, width):
    spec = np.fft.rfft(rng.standard_normal(n))
    f = np.fft.rfftfreq(n, 1 / SR)
    spec *= np.exp(-0.5 * ((f - center) / width) ** 2)
    out = np.fft.irfft(spec, n)
    return out / (abs(out).max() + 1e-9)


def whistle(dur, f_start, f_peak, f_end, peak_at=0.22, amp=1.0):
    n = int(dur * SR)
    t = np.arange(n) / SR
    u = t / dur
    # Tonhöhenverlauf: schneller Anstieg, langsamer Abfall
    rise = np.clip(u / peak_at, 0, 1)
    fall = np.clip((u - peak_at) / (1 - peak_at), 0, 1)
    f = np.where(u < peak_at,
                 f_start + (f_peak - f_start) * np.sin(rise * np.pi / 2),
                 f_peak + (f_end - f_peak) * fall ** 1.4)
    # leichtes Flattern der Stimme
    f *= 1 + 0.005 * np.sin(2 * np.pi * 38 * t + rng.uniform(0, 6)) \
           + 0.004 * rng.standard_normal(n).cumsum() / np.sqrt(n)
    ph = 2 * np.pi * np.cumsum(f) / SR
    tone = np.sin(ph) + 0.12 * np.sin(2 * ph + 0.4) + 0.05 * np.sin(3 * ph)
    breath = bandpass_noise(n, f_peak, 300) * 0.12
    # Hüllkurve: harter Einsatz, kurzer Halt, weiches Ende
    att = np.clip(t / 0.018, 0, 1) ** 2
    rel = np.clip((dur - t) / (dur * 0.6), 0, 1) ** 1.3
    env = att * rel * (0.85 + 0.15 * np.sin(np.pi * u))
    # kurzer stimmloser Vorschlag ("tsch") vor dem Pfiff
    pre = bandpass_noise(n, 3000, 700) * np.sin(np.pi * np.clip(t / 0.03, 0, 1)) * 0.12
    return amp * (env * (tone + breath) + pre)


def reverb(x, decay=0.35):
    """Kurzer Nachhall + schwaches Echo, wie im Freien zwischen Felsen."""
    out = np.concatenate([x, np.zeros(int(0.6 * SR))])
    for delay, g in [(0.023, 0.30), (0.041, 0.22), (0.067, 0.16), (0.11, 0.08)]:
        d = int(delay * SR)
        out[d:d + len(x)] += x * g
    return out


def call(pattern):
    """pattern: Liste von (startzeit, dauer, f_start, f_peak, f_end, amp)"""
    total = max(s + d for s, d, *_ in pattern) + 0.05
    x = np.zeros(int(total * SR))
    for s, d, fs, fp, fe, a in pattern:
        w = whistle(d, fs, fp, fe, amp=a)
        i = int(s * SR)
        x[i:i + len(w)] += w
    x = reverb(x)
    # Ende sauber ausblenden
    fade = int(0.08 * SR)
    x[-fade:] *= np.linspace(1, 0, fade)
    return x / abs(x).max() * 0.27


VARIANTS = {
    "marmot_1": [(0.05, 0.20, 1850, 2650, 1700, 1.0),
                 (0.55, 0.17, 1900, 2450, 1750, 0.6)],
    "marmot_2": [(0.05, 0.19, 1900, 2700, 1750, 0.9),
                 (0.52, 0.16, 1850, 2400, 1700, 0.6),
                 (1.00, 0.18, 1900, 2550, 1750, 0.7)],
    "marmot_3": [(0.05, 0.22, 1800, 2600, 1650, 1.0),
                 (0.50, 0.15, 1750, 2400, 1750, 0.6),
                 (1.05, 0.19, 1950, 2450, 1700, 0.75)],
}


def write_wav(path, x):
    pcm = (np.clip(x, -1, 1) * 32767).astype("<i2")
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())


if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else "."
    for name, pat in VARIANTS.items():
        write_wav(os.path.join(out, name + ".wav"), call(pat))
        print("wrote", name)
