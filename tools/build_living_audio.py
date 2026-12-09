"""Señal y ambiente de cápsula originales; no contienen voces ni muestras ajenas."""
import math
from pathlib import Path
import struct
import wave

target=Path(__file__).resolve().parent.parent/'assets/audio/living/prologo.wav'
target.parent.mkdir(parents=True,exist_ok=True)
rate=22050
samples=[]
for i in range(rate*9):
    t=i/rate
    value=.035*math.sin(2*math.pi*55*t)+.02*math.sin(2*math.pi*83*t)
    for start in [1.,2.3,5.5]:
        elapsed=t-start
        if 0<=elapsed<.18:
            value+=.16*math.sin(2*math.pi*660*elapsed)*math.sin(math.pi*elapsed/.18)
    value*=min(1,t/1.5,(9-t)/1.8)
    samples.append(struct.pack('<h',int(max(-1,min(1,value))*32767)))
with wave.open(str(target),'wb') as output:
    output.setnchannels(1); output.setsampwidth(2); output.setframerate(rate)
    output.writeframes(b''.join(samples))
print('Audio de prólogo generado:',target.name)
