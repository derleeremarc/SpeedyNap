"""Bereitet Sounds aus dem Ordner Sounds/ für das Spiel auf und erzeugt die Mond-Varianten.

Aufruf (im Projektordner):  python tools/make_sounds.py [--only-space]

1. Schneidet die Originale zu, normalisiert sie und speichert sie als OGG in assets/sounds/.
   Dauerschleifen (Rasenmäher, Reggae) bekommen eine Überblendung, damit die Naht nicht hörbar ist.
2. Erzeugt für jeden Effekt eine "Weltraum"-Variante in assets/sounds/space/
   (Flanger + Echo + Hall) - die werden auf der Mond-Karte abgespielt -
   und eine "Unterwasser"-Variante in assets/sounds/water/ (dumpf, blubbernd),
   dazu eine "Traum"-Variante in assets/sounds/dream/ (leiernd, schwebend, langer Hall).
   Musik bleibt ohne Effekt.
Benötigt ffmpeg im PATH und numpy.
"""
import os, subprocess, sys, tempfile, wave
import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "Sounds")
DST = os.path.join(ROOT, "assets", "sounds")
SPACE = os.path.join(DST, "space")
WATER = os.path.join(DST, "water")
DREAM = os.path.join(DST, "dream")
SR = 44100

# Name im Spiel: (Quelldatei, Start, Ende, Lautheit LUFS, Schleife?[, Filter vorab])
CLIPS = {
    "moo": ("Gegner - Kuh (Muh).mp3", 0.25, 1.65, -16, False),
    "moo_angry": ("Gegner - Kuh wütend.mp3", 0.0, 2.3, -14, False),
    "waffle": ("Turm - Waffel klebt.mp3", 0.0, 1.36, -16, False),
    "slime_1": ("Gegner - Schnecke (Schleim).mp3", 0.60, 1.03, -18, False),
    "slime_2": ("Gegner - Schnecke (Schleim).mp3", 1.75, 2.22, -18, False),
    "slime_3": ("Gegner - Schnecke (Schleim).mp3", 2.52, 2.94, -18, False),
    "hey": ("Boss - Trailrunner (Hey).mp3", 0.95, 1.944, -13, False),
    "erwachet": ("Boss - Zeugen (Erwachet).m4a", 1.40, 3.05, -13, False),
    "holy": ("Boss - Zeugen (Heiligenschein-Musik).mp3", 0.0, 3.75, -16, False),
    "lawnmower": ("Boss - Nachbar (Rasenmäher).mp3", 70.0, 84.0, -18, True),
    "reggae": ("Musik - Trailrunner (Reggae).mp3", 0.385, 7.60, -16, True),
    "giggle": ("Boss - Nichte und Neffe (Kichern).mp3", 0.0, 7.6, -17, True),
    "kids_scream": ("Boss - Nichte und Neffe (Schreien).mp3", 0.0, 4.368, -13, False),
    "chicken": ("Gegner - Huhn (Gackern).mp3", 0.0, 2.42, -17, False),
    "duck": ("Gegner - Ente (Quaken).mp3", 0.25, 0.75, -15, False),
    "thunder_1": ("Gegner - Gewitterwolke (Regen und Donner).mp3", 5.8, 9.5, -14, False),
    "thunder_2": ("Gegner - Gewitterwolke (Regen und Donner).mp3", 10.8, 14.5, -14, False),
    "thunder_3": ("Gegner - Gewitterwolke (Regen und Donner).mp3", 27.8, 31.5, -14, False),
    "rain": ("Gegner - Gewitterwolke (Regen und Donner).mp3", 21.4, 27.6, -20, True),
    "bricks_1": ("Turm - Klötzlikanone.mp3", 0.0, 1.38, -16, False),
    "bricks_2": ("Turm - Klötzlikanone.mp3", 5.34, 7.04, -16, False),
    "upgrade_1": ("Turm - Upgrade auf Stufe 2.mp3", 0.18, 1.70, -15, False),
    "upgrade_2": ("Turm - Upgrade auf Stufe 3.mp3", 0.0, 2.6, -15, False),
    "scooter": ("Gegner - Postbote Fahrzeug.mp3", 14.0, 30.0, -19, True),
    "doorbell": ("Gegner - Postbote Türklingel.mp3", 0.0, 2.7, -14, False),
    "reindeer": ("Gegner - Rentier.mp3", 0.0, 6.0, -20, True),
    "santa_intro": ("Boss - Santa.mp3", 0.0, 2.6, -15, False),
    "sleigh": ("Boss - Santa.mp3", 3.0, 24.0, -19, True),
    "krampus_1": ("Boss - Krampus.mp3", 0.35, 3.4, -13, False),
    "krampus_2": ("Boss - Krampus.mp3", 4.2, 8.1, -13, False),
    "krampus_3": ("Boss - Krampus.mp3", 8.6, 12.9, -13, False),
    "ski": ("Boss - Skifahrer (Fahrgeräusch).mp3", 14.0, 30.0, -21, True),
    "skier_yeah": ("Boss - Skifahrer (Yeah).mp3", 0.2, 1.75, -13, False),
    "snowcat": ("Boss - Pistenbully (Motor).mp3", 0.3, 6.6, -19, True),
    "trex": ("Boss - T-Rex (Brüllen).mp3", 0.05, 3.5, -12, False),
    "ptero": ("Gegner - Flugsaurier (Kreischen).mp3", 0.05, 0.7, -15, False),
    "snowball_throw": ("Turm - Schneeballwerfer (Wurf).mp3", 0.0, 0.5, -18, False),
    "dryer": ("Turm - Föhn (Gebläse).mp3", 1.0, 8.6, -20, True),
    "bubbles": ("Turm - Seifenblasen-Maschine (Blubbern).mp3", 0.15, 1.6, -18, False),
    "catnip": ("Turm - Katzenminze.mp3", 0.0, 3.4, -17, False),
    "snowball_hit": ("Turm - Schneeballwerfer (Treffer).mp3", 0.0, 0.5, -16, False),
    "ufo": ("Boss - Ufo (Wabern).mp3", 0.25, 5.0, -19, True),
    "portal": ("Turm - Portal-Kanone.mp3", 0.15, 2.0, -16, False),
    "bat": ("Gegner - Fledermaus.mp3", 0.2, 1.6, -17, False),
    "owl_1": ("Gegner - Eule.mp3", 0.4, 1.6, -16, False),
    "owl_2": ("Gegner - Eule.mp3", 3.7, 5.2, -16, False),
    "gong": ("Turm - Gong.mp3", 0.95, 5.6, -15, False, "afade=t=out:st=3.6:d=1.0"),
    "bear": ("Gegner - Bär.mp3", 0.05, 1.1, -14, False),
    "clownfish": ("Gegner - Clownfisch.mp3", 0.0, 1.15, -17, False),
    "parrotfish": ("Gegner - Papageienfisch.mp3", 0.55, 1.75, -17, False),
    "angler": ("Gegner - Anglerfisch.mp3", 5.0, 8.7, -24, True),
    "splash": ("Gegner - Fische (Platschen).mp3", 0.3, 1.3, -16, False),
    "whale": ("Boss - Buckelwal Timmy.wav", 0.2, 1.35, -12, False),
    "shark": ("Boss - Hai.mp3", 0.0, 12.0, -18, True),
    "drums": ("Boss - Drummer.mp3", 2.0, 18.0, -17, True),
    "riff": ("Boss - Gitarristin (Riff).mp3", 1.1, 5.6, -13, False, "afade=t=out:st=3.8:d=0.7"),
    "guitar_yeah": ("Boss - Gitarristin (Yeah).mp3", 0.0, 1.95, -12, False),
    "panda": ("Gegner - Panda.mp3", 0.2, 0.95, -14, False),
    "popcorn_1": ("Turm - Popcorn-Flak.mp3", 7.35, 7.9, -17, False),
    "popcorn_2": ("Turm - Popcorn-Flak.mp3", 11.3, 11.85, -17, False),
    "popcorn_3": ("Turm - Popcorn-Flak.mp3", 14.45, 15.0, -17, False),
    "gnome_1": ("Boss - Gnom.mp3", 1.05, 2.05, -13, False),
    "gnome_2": ("Boss - Gnom.mp3", 3.25, 4.15, -13, False),
    "gallop": ("Boss - Kopfloser Reiter (Galopp).mp3", 0.0, 8.0, -17, True),
    "neigh": ("Boss - Kopfloser Reiter (Wiehern).mp3", 0.0, 1.55, -12, False),
    "snort": ("Boss - Kopfloser Reiter (Schnauben).mp3", 0.1, 1.2, -14, False),
    # Oktoberfest: Masskrug klirrt; "Jo freili" (Windows-Stimme, auf Frauenstimme angehoben)
    "krug": ("Boss - Kellnerin (Krug).mp3", 0.0, 1.28, -14, False),
    "jo_freili_1": ("Boss - Kellnerin (Jo freili).wav", 0.0, 1.32, -12, False, "rubberband=pitch=1.42:tempo=0.9,highpass=f=140,equalizer=f=2600:t=q:w=1.2:g=3"),
    "jo_freili_2": ("Boss - Kellnerin (Jo freili).wav", 2.32, 3.72, -12, False, "rubberband=pitch=1.42:tempo=0.9,highpass=f=140,equalizer=f=2600:t=q:w=1.2:g=3"),
    # Piratenschiff und Burg
    "arrr": ("Boss - Pirat (Arrr).mp3", 0.0, 1.52, -12, False),
    "sword_1": ("Boss - Pirat (Säbel).mp3", 0.0, 1.1, -14, False),
    "sword_2": ("Boss - Pirat (Säbel).mp3", 1.70, 2.07, -14, False),
    "king": ("Boss - Ritter (King).mp3", 0.0, 5.28, -13, False),
    # Murmelschleuder: kurzes Anrollen; Ufo-Traktorstrahl: so lang wie der Strahl
    "marble": ("Turm - Murmelschleuder.mp3", 0.45, 1.25, -17, False, "afade=t=out:st=0.5:d=0.3"),
    "marble_hit_1": ("Turm - Murmelschleuder (Treffer).mp3", 0.625, 0.93, -16, False),
    "marble_hit_2": ("Turm - Murmelschleuder (Treffer).mp3", 0.955, 1.11, -16, False),
    # Turmwahl: abwählen bzw. nur anschauen (alle Plätze belegt)
    "tower_off": ("Turm - Abwählen.mp3", 0.0, 0.32, -17, False),
    "map_select": ("Menü - Level wählen.mp3", 0.0, 0.048, -16, False),
    "tower_select": ("Turm - Info (kein Platz frei).mp3", 0.05, 0.21, -17, False),
    # Traumland: Grunzen des fliegenden Schweins, Zauberstaub des Sandmanns
    "pig": ("Gegner - Fliegendes Schwein.mp3", 0.40, 0.70, -17, False),
    "sandman": ("Boss - Sandmann.mp3", 0.38, 3.05, -15, False, "afade=t=out:st=2.3:d=0.37"),
    # Strand: Scherenklappern der Riesenkrabbe; Gletscher: Pinguine und Eisbär-Brüllen
    "crab_1": ("Boss - Riesenkrabbe.mp3", 0.0, 2.4, -15, False, "afade=t=out:st=2.0:d=0.4"),
    "crab_2": ("Boss - Riesenkrabbe.mp3", 3.44, 5.87, -15, False, "afade=t=out:st=2.0:d=0.43"),
    "penguin_1": ("Gegner - Pinguin.mp3", 0.08, 1.2, -18, False),
    "penguin_2": ("Gegner - Pinguin.mp3", 1.2, 2.26, -18, False),
    "polarbear": ("Boss - Eisbär.mp3", 0.6, 2.45, -13, False, "afade=t=out:st=1.5:d=0.35"),
    # Gym, 80er-Sci-Fi, Karneval
    "gymbro": ("Boss - Gym Bro.m4a", 0.65, 6.65, -12, False, "afade=t=out:st=5.7:d=0.3"),
    "retrobot": ("Boss - Roboter (80er).mp3", 0.08, 4.5, -14, False, "afade=t=out:st=3.6:d=0.8"),
    "capoeira_1": ("Boss - Capoeira (Tritt 1).mp3", 0.0, 0.2, -14, False),
    "capoeira_2": ("Boss - Capoeira (Tritt 2).mp3", 0.08, 0.42, -14, False),
    "tractor": ("Boss - Ufo (Traktorstrahl).mp3", 0.05, 2.95, -17, False, "afade=t=out:st=2.4:d=0.5"),
    # etwa so lang, wie er zum Blasen stehen bleibt, sanft ausgeblendet
    "alphorn_1": ("Boss - Alphornbläser.mp3", 0.45, 4.9, -13, False, "afade=t=out:st=3.5:d=0.95"),
    "alphorn_2": ("Boss - Alphornbläser.mp3", 17.4, 21.85, -13, False, "afade=t=out:st=3.5:d=0.95"),
    # zwei Takte ab einem Schlag (ein Takt dauert 4 s)
    "dragon": ("Boss - Festdrache (Trommeln).mp3", 6.2, 14.2, -19, True),
    # Etwas tiefer (Klangfarbe bleibt weiblich) und älter: zittriges Vibrato,
    # schwankende Lautstärke, weniger Brillanz, etwas Nasalität
    "telefono": ("Boss - Italienischlehrerin (Telefono).mp3", 0.05, 1.42, -12, False,
                 "rubberband=pitch=0.85:formant=preserved,vibrato=f=6.5:d=0.22,"
                 "tremolo=f=7:d=0.18,highpass=f=170,equalizer=f=1300:t=q:w=1.0:g=4,"
                 "equalizer=f=3000:t=q:w=1.5:g=2,lowpass=f=6500"),
}
MUSIC = {
    "music_city": ("Musik - Stadt.mp3", 0.0, 159.0),
    "music_moon": ("Musik - Mond.mp3", 0.0, 144.8),
    "dj": ("DJ - Slowdown.mp3", 15.97, 47.5, -13),   # lauter als die übrige Musik
    "music_xmas": ("Musik - Weihnachten.mp3", 0.0, 27.94),   # ab dem Drop, Hauptteil (120 BPM)
    "music_mountain": ("Musik - Berg.mp3", 0.0, 175.39),
    "music_dino": ("Musik - Urzeit.mp3", 1.418, 27.93),        # ab dem ersten Schlag, 14 Takte (~127 BPM)
    "music_alp": ("Musik - Alp.mp3", 0.0, 21.864),
    "music_china": ("Musik - China.mp3", 0.0, 26.044),
    "music_rock": ("Musik - Rockkonzert.mp3", 0.0, 129.17),
    "music_ocean": ("Musik - Unterwasser.mp3", 0.0, 120.0),
    "music_ireland": ("Musik - Irland.mp3", 0.0, 71.1),
    # gekürzt bis zu einer leiseren Stelle, sanft ausgeblendet (läuft in Schleife)
    "music_oktoberfest": ("Musik - Oktoberfest.mp3", 0.26, 80.0, -18, "afade=t=out:st=77.7:d=2"),
    "music_pirates": ("Musik - Piratenschiff.mp3", 0.83, 76.0, -18, "afade=t=out:st=73.2:d=2"),
    "music_castle": ("Musik - Burg.mp3", 1.06, 85.0, -18, "afade=t=out:st=81.9:d=2"),
    "music_beach": ("Musik - Strand.mp3", 0.16, 90.0, -18, "afade=t=out:st=88.0:d=2"),
    "music_glacier": ("Musik - Gletscher.mp3", 0.39, 88.5, -18, "afade=t=out:st=86.5:d=2"),
    "music_gym": ("Musik - Gym.mp3", 0.0, 92.0, -18, "afade=t=out:st=90.0:d=2"),
    "music_retro": ("Musik - 80er.mp3", 0.0, 92.0, -18, "afade=t=out:st=90.0:d=2"),
    "music_carnival": ("Musik - Karneval.mp3", 0.0, 68.6, -18, "afade=t=out:st=67.0:d=1.6"),
    "music_dream": ("Musik - Traumland.mp3", 0.63, 118.3, -18, "afade=t=out:st=115.7:d=2"),
}
# Diese Effekte sind Dauerschleifen: Weltraum-Variante ohne Echo-Ausklang
LOOPS = {"purr", "vacuum", "flame", "bees", "bike", "lawnmower", "reggae", "giggle", "rain", "scooter", "reindeer", "sleigh", "ski", "snowcat", "dryer", "ufo", "dragon", "shark", "drums", "angler", "gallop"}
NO_SPACE = {"tower_off", "tower_select", "map_select",   # nur im Menü
            "music_oktoberfest", "music_pirates", "music_castle", "music_dream", "pig", "sandman",
            "music_beach", "music_glacier", "crab_1", "crab_2", "penguin_1", "penguin_2", "polarbear",
            "music_gym", "music_retro", "music_carnival", "gymbro", "retrobot", "capoeira_1", "capoeira_2",
            # nur auf den eigenen Karten zu hören, brauchen keine Mond-/Unterwasser-Variante
            "krug", "jo_freili_1", "jo_freili_2", "arrr", "sword_1", "sword_2", "king", "lullaby", "music_city", "music_moon", "reggae", "dj", "music_xmas", "music_mountain", "music_dino", "music_alp", "music_china", "music_rock", "music_ocean", "music_ireland"}


def run(args):
    subprocess.run(["ffmpeg", "-v", "error", "-y"] + args, check=True)


def read_raw(path, start, end, filters):
    with tempfile.TemporaryDirectory() as tmp:
        raw = os.path.join(tmp, "a.raw")
        run(["-ss", str(start), "-to", str(end), "-i", path, "-af", filters, "-ac", "1", "-ar", str(SR), "-f", "f32le", raw])
        return np.fromfile(raw, dtype=np.float32)


def write_ogg(x, out, quality=4):
    with tempfile.TemporaryDirectory() as tmp:
        w = os.path.join(tmp, "a.wav")
        pcm = (np.clip(x, -1, 1) * 32767).astype("<i2")
        with wave.open(w, "wb") as f:
            f.setnchannels(1)
            f.setsampwidth(2)
            f.setframerate(SR)
            f.writeframes(pcm.tobytes())
        run(["-i", w, "-c:a", "libvorbis", "-q:a", str(quality), out])


def seamless(x, fade_s=0.6):
    """Ende in den Anfang überblenden, damit die Schleife nahtlos läuft."""
    n = int(fade_s * SR)
    head, body, tail = x[:n], x[n:-n], x[-n:]
    t = np.linspace(0, 1, n, dtype=np.float32)
    mix = tail * np.cos(t * np.pi / 2) + head * np.sin(t * np.pi / 2)
    return np.concatenate([body, mix])


def make_clips():
    for name, (src, a, b, lufs, loop, *pre) in CLIPS.items():
        chain = (pre[0] + "," if pre else "") + f"loudnorm=I={lufs}:TP=-1.5:LRA=11"
        x = read_raw(os.path.join(SRC, src), a, b, chain)
        fade = int(0.01 * SR)
        if loop:
            x = seamless(x)
        else:
            x[:fade] *= np.linspace(0, 1, fade)
            x[-fade * 4:] *= np.linspace(1, 0, fade * 4)
        write_ogg(x, os.path.join(DST, name + ".ogg"))
        print("clip", name, round(len(x) / SR, 2), "s")
    for name, (src, a, b, *opt) in MUSIC.items():
        out = os.path.join(DST, name + ".ogg")
        level = opt[0] if opt else -18
        extra = "," + opt[1] if len(opt) > 1 else ""
        run(["-ss", str(a), "-to", str(b), "-i", os.path.join(SRC, src),
             "-af", f"loudnorm=I={level}:TP=-1.5:LRA=11,afade=t=in:d=0.05{extra}", "-ar", str(SR), "-c:a", "libvorbis", "-q:a", "3", out])
        print("music", name)


def make_space(names=None):
    os.makedirs(SPACE, exist_ok=True)
    for f in sorted(os.listdir(DST)):
        if not f.endswith(".ogg"):
            continue
        name = f[:-4]
        if name in NO_SPACE or (names and name not in names):
            continue
        src = os.path.join(DST, f)
        out = os.path.join(SPACE, f)
        if name in LOOPS:
            fx = "flanger=delay=3:depth=4:speed=0.35:regen=40,chorus=0.7:0.9:40|60:0.4|0.3:0.3|0.5:2|1.5"
        else:
            fx = ("apad=pad_dur=0.9,flanger=delay=3:depth=4:speed=0.5:regen=45,"
                  "aecho=0.85:0.7:110|230|380:0.42|0.28|0.16,lowpass=f=7000")
        run(["-i", src, "-af", fx, "-ac", "1", "-ar", str(SR), "-c:a", "libvorbis", "-q:a", "4", out])
        print("space", name)


def make_water(names=None):
    """Unter Wasser: dumpf (Tiefpass), leicht schwankend und etwas hallend wie in einem Becken."""
    os.makedirs(WATER, exist_ok=True)
    for f in sorted(os.listdir(DST)):
        if not f.endswith(".ogg"):
            continue
        name = f[:-4]
        if name in NO_SPACE or (names and name not in names):
            continue
        src = os.path.join(DST, f)
        out = os.path.join(WATER, f)
        fx = "lowpass=f=900,lowpass=f=1400,vibrato=f=4:d=0.12,chorus=0.6:0.9:45|65:0.35|0.3:0.3|0.45:1.5|1.1"
        if name not in LOOPS:
            fx = "apad=pad_dur=0.4," + fx + ",aecho=0.8:0.6:70|140:0.3|0.15"
        run(["-i", src, "-af", fx + ",volume=4dB,alimiter=limit=0.95", "-ac", "1", "-ar", str(SR), "-c:a", "libvorbis", "-q:a", "4", out])
        print("water", name)


def make_dream(names=None):
    """Traumland: langsamer und tiefer (wie ein Tonband, das leiert), schwebend und mit langem Hall."""
    os.makedirs(DREAM, exist_ok=True)
    for f in sorted(os.listdir(DST)):
        if not f.endswith(".ogg"):
            continue
        name = f[:-4]
        if name.startswith("music_") or name in ("lullaby", "dj", "tower_off", "tower_select", "map_select") or (names and name not in names):
            continue
        src = os.path.join(DST, f)
        out = os.path.join(DREAM, f)
        fx = (f"asetrate={int(SR * 0.9)},aresample={SR},vibrato=f=1.6:d=0.25,"
              "chorus=0.6:0.9:50|70:0.4|0.32:0.25|0.4:1.2|0.9,lowpass=f=7500")
        if name not in LOOPS:
            fx = "apad=pad_dur=1.0," + fx + ",aecho=0.8:0.75:170|340|560:0.35|0.24|0.14"
        run(["-i", src, "-af", fx + ",volume=2dB,alimiter=limit=0.95", "-ac", "1", "-ar", str(SR), "-c:a", "libvorbis", "-q:a", "3", out])
        print("dream", name)


if __name__ == "__main__":
    # Optional: Namen angeben, um nur diese Clips (und ihre Weltraum-Varianten) neu zu erzeugen
    names = [a for a in sys.argv[1:] if not a.startswith("--")]
    if names:
        CLIPS = {k: v for k, v in CLIPS.items() if k in names}
        MUSIC = {k: v for k, v in MUSIC.items() if k in names}
    if "--only-space" not in sys.argv:
        make_clips()
    make_space(names)
    make_water(names)
    make_dream(names)
