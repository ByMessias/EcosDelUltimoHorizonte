"""Audio original del menú, síntesis reproducible con Python estándar."""
from pathlib import Path
from array import array
import math
import random
import struct
import wave

RATE = 22050
ROOT = Path(__file__).resolve().parent.parent / "assets" / "ui"
ROOT.mkdir(parents=True, exist_ok=True)
TAU = math.tau

def save(name, left, right=None, peak=0.7):
    right = left if right is None else right
    amplitude = max(max(abs(x) for x in left), max(abs(x) for x in right), 0.001)
    data = array('h')
    for l, r in zip(left, right):
        data.extend((int(l / amplitude * peak * 32767), int(r / amplitude * peak * 32767)))
    with wave.open(str(ROOT / name), 'wb') as output:
        output.setnchannels(2)
        output.setsampwidth(2)
        output.setframerate(RATE)
        output.writeframes(data.tobytes())

duration = 32
count = RATE * duration
notes = [[110, 164.8138, 220, 261.6256], [87.3071, 130.8128, 174.6141, 220],
         [130.8128, 164.8138, 195.9977, 261.6256], [97.9989, 146.8324, 195.9977, 246.9417]]
frequencies = [[round(f * duration) / duration for f in chord] for chord in notes]
music = array('f')
for i in range(count):
    t = i / RATE
    chord = int(t / 8)
    blend = min((t % 8) / 1.4, 1)
    blend = 0.5 - 0.5 * math.cos(blend * math.pi)
    value = 0.0
    for index, weight in [((chord - 1) % 4, 1 - blend), (chord, blend)]:
        if weight < 0.001:
            continue
        for j, f in enumerate(frequencies[index]):
            p = TAU * f * t
            value += weight * (math.sin(p) + 0.20 * math.sin(2 * p) + 0.055 * math.sin(3 * p)) * 0.055
        value += weight * math.sin(TAU * round(frequencies[index][0] * 0.5 * duration) / duration * t) * 0.08
    beat = t % 2
    value += math.sin(TAU * (49 * beat + 20 * (1 - math.exp(-beat * 15)))) * math.exp(-beat * 10) * 0.07
    bell = t % 4
    f = frequencies[chord][(int(t / 4) % 3) + 1] * 4
    value += (math.sin(TAU * f * bell) + 0.16 * math.sin(TAU * f * 2 * bell)) * min(bell / 0.025, 1) * math.exp(-bell * 2) * 0.04
    music.append(value)
left = array('f', (music[i] + music[(i - int(RATE * .31)) % count] * .25 + music[(i - int(RATE * .92)) % count] * .12 for i in range(count)))
right = array('f', (music[i] + music[(i - int(RATE * .43)) % count] * .25 + music[(i - int(RATE * 1.13)) % count] * .12 for i in range(count)))
save('horizonte_menu.wav', left, right)

rng = random.Random(20261202)
intro = []
filtered = 0.0
for i in range(int(RATE * 2.8)):
    t = i / RATE
    envelope = math.sin(min(1, t / 2.8) * math.pi) ** 1.5
    filtered = filtered * .94 + rng.uniform(-1, 1) * .06
    value = (math.sin(TAU * (48 * t + 11 * t * t)) * .24 + filtered * .35) * envelope
    if t > 1.65:
        b = t - 1.65
        value += (math.sin(TAU * 660 * b) + .4 * math.sin(TAU * 990 * b)) * math.exp(-b * 4) * min(b / .015, 1) * .12
    intro.append(value)
save('despertar_intro.wav', intro, peak=.65)
for name, frequency, length, peak in [('menu_confirm.wav',660,.11,.35),('menu_focus.wav',330,.045,.20)]:
    sound = []
    for i in range(int(RATE * length)):
        t = i / RATE
        envelope = math.sin(t / length * math.pi) ** 2
        sound.append((math.sin(TAU * frequency * t) + .25 * math.sin(TAU * frequency * 1.5 * t)) * envelope)
    save(name,sound,peak=peak)
print('MENU_AUDIO_OK: ambiente estéreo 32 s, entrada 2,8 s y dos señales de interfaz')
