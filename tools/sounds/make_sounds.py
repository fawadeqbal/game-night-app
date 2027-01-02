"""Makes every sound of the app: `python3 tools/sounds/make_sounds.py`. Needs numpy.

The melodies are the web app's (`beep` in its js/app.js), so both apps say the same thing. The dice, the pieces and the
crowd are struck and mixed here instead of beeped. Nothing is recorded, so nothing needs a licence.
"""
from pathlib import Path
import wave

import numpy as np

RATE = 32_000
OUT = Path(__file__).resolve().parents[2] / 'apps/game/assets/sounds'
chance = np.random.default_rng(6)

NOTES = {
    'great': [523, 659, 784, 1047],
    'loss': [392, 330, 262, 196],
    'points': [523, 784],
    'win': [523, 659, 784, 1047, 1319],
    'turn': [659, 880],
    'join': [784, 988],
    'roll': [330, 392, 330, 440],
    'tick': [1175],
}


def seconds(length):
    return np.arange(int(length * RATE)) / RATE


def mix(length, *parts):
    """Each part is (when, sound)."""
    out = np.zeros(int(length * RATE))
    for at, sound in parts:
        start = int(at * RATE)
        sound = sound[:len(out) - start]
        out[start:start + len(sound)] += sound
    return out


def band(sound, low, high):
    """Keeps what lies between two pitches, with soft edges."""
    pitch = np.fft.rfftfreq(len(sound), 1 / RATE)
    keep = 1 / (1 + (low / np.maximum(pitch, 1)) ** 4) / (1 + (pitch / high) ** 4)
    return np.fft.irfft(np.fft.rfft(sound) * keep, len(sound))


def struck(modes, length=.12, noise=0.):
    """A small hard thing that is hit: its own pitches, each dying away. A mode is (pitch, loudness, how long)."""
    t = seconds(length)
    out = sum(v * np.sin(2 * np.pi * f * t) * np.exp(-t / d) for f, v, d in modes)
    if noise:
        out += noise * band(chance.uniform(-1, 1, len(t)), 900, 7000) * np.exp(-t / .004)
    return out * np.minimum(1, t / .0008)


def bar(pitch, length=.5):
    """A wooden bar, like a marimba's."""
    return struck([(pitch, 1, .16), (pitch * 3.93, .22, .04), (pitch * 9.2, .06, .012)], length, noise=.12)


def tune(notes, step, note):
    last = note(notes[-1])
    return mix(step * (len(notes) - 1) + len(last) / RATE, *((i * step, note(f)) for i, f in enumerate(notes)))


# ---- Classic ----

def die(hard):
    """One knock of a die on the board. No two are the same."""
    f = chance.uniform(.88, 1.14)
    return hard * struck([(1750 * f, .7, .011), (2900 * f, .55, .008), (4600 * f, .3, .005), (190, .5, .028)],
                         noise=.7)


def roll():
    """Two dice shaken out of the hand, coming to rest as they do on the screen."""
    times = [0, .055, .10, .17, .215, .30, .345, .44, .49, .60, .66]
    return mix(.85, *((at + chance.uniform(0, .012), die(1 - .85 * (at / .8) ** .7)) for at in times))


def clack(hard=1.):
    """One piece against another."""
    return hard * struck([(2350, .8, .012), (3900, .5, .007), (6100, .25, .004), (520, .3, .012)], .09, noise=.5)


def shot():
    """The finger against the striker."""
    return mix(.16, (0, .8 * struck([(240, .9, .022), (900, .5, .012)], .14, noise=.8)), (.006, clack(.6)))


def pocket():
    """A piece drops into the net and rests against the wood."""
    return mix(.42, (0, clack(.45)), (.05, struck([(150, 1, .05), (310, .5, .03)], .3, noise=.25)),
               (.17, .4 * struck([(180, .8, .03), (1200, .3, .01)], .2, noise=.2)))


def bow():
    """The string snaps forward, the limbs hum after it, and the arrow hisses away."""
    t = seconds(.5)
    hiss = band(chance.uniform(-1, 1, len(t)), 1500, 6500) * np.exp(-t / .10) * np.minimum(1, t / .012) * .55
    hum = sum(v * np.sin(2 * np.pi * f * t * (1 - .03 * t)) * np.exp(-t / d)
              for f, v, d in ((118, .55, .09), (236, .32, .06), (355, .16, .04)))
    return mix(.5, (0, .9 * struck([(310, .9, .018), (720, .5, .010), (1900, .3, .005)], .12, noise=1.1)),
               (.004, hum), (.008, hiss))


def arrow():
    """It goes deep into the straw, and the shaft trembles."""
    t = seconds(.34)
    tremble = .16 * np.sin(2 * np.pi * 92 * t) * np.exp(-t / .07) * (1 + .5 * np.sin(2 * np.pi * 23 * t))
    return mix(.34, (0, struck([(95, 1, .035), (210, .7, .020), (640, .3, .008)], .2, noise=.9)),
               (.002, .5 * band(chance.uniform(-1, 1, len(t)), 250, 2400) * np.exp(-t / .022)), (.01, tremble))


def low(pitch):
    """A tired horn, for bad news. Not harsh: it is heard often."""
    t = seconds(.34)
    bend = pitch * (1 - .06 * t / .34)
    wave_ = sum(np.sin(2 * np.pi * np.cumsum(bend) / RATE * k) / k ** 1.5 for k in range(1, 7))
    return .55 * wave_ * np.minimum(1, t / .012) * np.exp(-t / .13)


# ---- Stadium ----

def crowd(length, whistles):
    """A stand that cheers: many voices, claps and a whistle or two."""
    t = seconds(length)
    voices = band(chance.uniform(-1, 1, len(t)), 350, 2100)
    voices *= .75 + .25 * np.sin(2 * np.pi * 3.1 * t + 2 * np.sin(2 * np.pi * .7 * t))
    claps = np.zeros(len(t))
    for at in np.sort(chance.uniform(.1, length * .8, int(60 * length))):
        clap = band(chance.uniform(-1, 1, int(.02 * RATE)), 800, 4200) * np.exp(-seconds(.02) / .005)
        claps += mix(length, (at, clap * chance.uniform(.15, .5)))[:len(t)]
    out = 2.2 * voices + claps
    for i in range(whistles):
        w = seconds(.34)
        pitch = np.interp(w, [0, .18, .34], [1800, 2600, 1900])
        out += mix(length, (.25 + .4 * i, .16 * np.sin(2 * np.pi * np.cumsum(pitch) / RATE) * np.hanning(len(w))))[:len(t)]
    swell = np.interp(t, [0, .25, length * .5, length], [0, 1, .85, 0]) ** 1.4
    return out * swell


def groan():
    """The same stand when it goes wrong: ohhh."""
    t = seconds(1.25)
    out = np.zeros(len(t))
    for _ in range(14):
        pitch = chance.uniform(110, 250) * np.interp(t, [0, 1.25], [1.12, .7])
        phase = 2 * np.pi * np.cumsum(pitch * (1 + .012 * np.sin(2 * np.pi * chance.uniform(4, 7) * t))) / RATE
        out += sum(np.sin(k * phase + chance.uniform(0, 6)) / k for k in range(1, 9))
    return band(out, 180, 750) * np.interp(t, [0, .14, .5, 1.25], [0, 1, .7, 0])


# ---- From the locker ----

def blip(pitch, falls=False):
    """8 bits, an octave up."""
    t = seconds(.09)
    f = 2 * pitch * (np.power(.25, t / .09) if falls else np.ones(len(t)))
    return np.sign(np.sin(2 * np.pi * np.cumsum(f) / RATE)) * np.exp(-t / .03) * np.minimum(1, (.09 - t) / .004)


def bell(length):
    def note(pitch):
        return struck([(pitch, 1, length / 4), (pitch * 2.76, .26, length / 6), (pitch * 5.4, .08, length / 14)], length)
    return note


def save(name, sound, peak):
    """[peak] is how loud it is next to the others."""
    end = np.minimum(1, np.arange(len(sound))[::-1] / (.01 * RATE))
    sound = sound * end
    data = (sound / np.abs(sound).max() * peak * 32767).astype('<i2')
    path = OUT / f'{name}.wav'
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), 'wb') as file:
        file.setnchannels(1)
        file.setsampwidth(2)
        file.setframerate(RATE)
        file.writeframes(data.tobytes())


# How loud each is, from 0 to 1. What is heard often is quiet.
LOUD = {'great': .5, 'loss': .42, 'points': .4, 'win': .55, 'turn': .45, 'join': .38, 'roll': .5, 'tick': .3}


def main():
    save('classic/tap', struck([(880, 1, .008)], .04), .16)
    save('classic/roll', roll(), LOUD['roll'])
    save('classic/shot', shot(), .6)
    save('classic/clack', clack(), .6)
    save('classic/pocket', pocket(), .6)
    save('classic/tick', struck([(1180, 1, .02), (2360, .2, .01)], .1), LOUD['tick'])
    for name in ['great', 'points', 'win', 'turn', 'join']:
        save(f'classic/{name}', tune(NOTES[name], .1, bar), LOUD[name])
    save('classic/loss', tune(NOTES['loss'], .11, low), LOUD['loss'])

    for name, length, whistles in [('great', 1.5, 1), ('win', 2.4, 2)]:
        cheer = crowd(length, whistles)
        song = tune(NOTES[name], .1, bar)
        save(f'stadium/{name}', mix(length, (.05, cheer / np.abs(cheer).max()), (0, .7 * song)), .7)
    save('stadium/loss', groan(), .5)

    for name, notes in NOTES.items():
        save(f'arcade/{name}', tune(notes, .07, lambda f: blip(f, name == 'loss')), LOUD[name] * .55)
        save(f'chimes/{name}', tune(notes, .14, bell(.25 if name == 'tick' else .9)), LOUD[name] * .9)

    # Last, so that the chance in the others stays as it was.
    save('classic/bow', bow(), .6)
    save('classic/arrow', arrow(), .65)


if __name__ == '__main__':
    main()
