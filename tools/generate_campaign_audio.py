"""Síntesis original reproducible; Python estándar, sin muestras externas."""
from pathlib import Path
from array import array
import math
import random
import wave

ROOT = Path(__file__).resolve().parent.parent / 'assets' / 'audio'
ROOT.mkdir(parents=True, exist_ok=True)
RATE = 22050
TAU = math.tau

def save(name, samples, peak):
    scale = peak * 32767 / max(.001, max(abs(x) for x in samples))
    data = array('h', (round(x * scale) for x in samples))
    with wave.open(str(ROOT / (name + '.wav')), 'wb') as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        out.writeframes(data.tobytes())

for name, root, beat, bright in [('refugio', 110, 4, .1), ('barrio', 98, 2, .16), ('asteria', 82.4, 2, .22), ('combate', 73.4, .5, .32), ('epilogo', 130.8, 4, .07)]:
    length = 16
    notes = [round(root * ratio * length) / length for ratio in [1, 1.5, 2, 2.4]]
    samples = array('f')
    # Frecuencias y modulaciones periódicas alineadas en 16 s, incluido el pulso.
    for i in range(RATE * length):
        t = i / RATE
        pad = sum(math.sin(TAU * f * t) * (.14 + .035 * math.sin(TAU * (j + 1) * t / length)) for j, f in enumerate(notes))
        phase = t % beat
        pulse = math.sin(TAU * notes[0] / 2 * t) * math.exp(-phase * 12) * bright
        air = math.sin(TAU * notes[2] * 4 * t) * math.sin(TAU * t / 16) ** 2 * .018
        samples.append(pad + pulse + air)
    save(name, samples, .48)

rng = random.Random(20261206)
for name, duration, frequency, noise in [('salto', .18, 390, .03), ('paso', .075, 90, .4), ('esquiva', .24, 140, .8), ('ataque', .16, 180, .7), ('impacto', .18, 75, .8), ('herida', .26, 64, .4), ('curacion', .65, 440, .01), ('eco', .7, 660, .03), ('aviso', .3, 220, .03), ('victoria', 1.1, 330, .01)]:
    samples = []
    filtered = 0
    for i in range(int(RATE * duration)):
        t = i / RATE
        x = t / duration
        filtered = .8 * filtered + .2 * rng.uniform(-1, 1)
        envelope = math.sin(math.pi * x) ** 2 * math.exp(-x * 2)
        tone = math.sin(TAU * frequency * (t + t * t * .2))
        samples.append((tone * (1 - noise) + filtered * noise * 3) * envelope)
    save(name, samples, .38 if name != 'paso' else .2)
print('E11_AUDIO_OK: cinco ambientes musicales y diez efectos originales')
