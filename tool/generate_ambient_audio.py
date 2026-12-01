import math
import random
import struct
import wave
from pathlib import Path

RATE = 22_050
DURATION = 16
COUNT = RATE * DURATION
OUTPUT = Path(__file__).parents[1] / "assets" / "audio"
TAU = math.tau


def noise(rng):
    return [rng.uniform(-1.0, 1.0) for _ in range(COUNT)]


def lowpass(values, cutoff):
    alpha = 1.0 - math.exp(-TAU * cutoff / RATE)
    output = []
    current = 0.0
    for value in values:
        current += alpha * (value - current)
        output.append(current)
    return output


def highpass(values, cutoff):
    low = lowpass(values, cutoff)
    return [value - base for value, base in zip(values, low)]


def sine(frequency, amplitude=1.0, phase=0.0):
    return [amplitude * math.sin(TAU * frequency * index / RATE + phase) for index in range(COUNT)]


def mix(*layers):
    output = [0.0] * COUNT
    for values, gain in layers:
        for index, value in enumerate(values):
            output[index] += value * gain
    return output


def pulses(rng, density, decay, low=900, high=3600):
    output = [0.0] * COUNT
    events = int(DURATION * density)
    length = int(decay * RATE)
    for _ in range(events):
        start = rng.randrange(COUNT)
        frequency = rng.uniform(low, high)
        amplitude = rng.uniform(0.2, 0.8)
        for offset in range(length):
            index = (start + offset) % COUNT
            envelope = math.exp(-5.0 * offset / max(1, length))
            output[index] += math.sin(TAU * frequency * offset / RATE) * envelope * amplitude
    return output


def smooth_loop(values):
    fade = RATE * 2
    output = values[:]
    for index in range(fade):
        blend = index / fade
        left = output[index]
        right = output[-fade + index]
        merged = left * blend + right * (1.0 - blend)
        output[index] = merged
        output[-fade + index] = merged
    peak = max(max(values), -min(values), 0.001)
    gain = 0.78 / peak
    return [math.tanh(value * gain * 1.35) * 0.72 for value in output]


def write(name, values):
    OUTPUT.mkdir(parents=True, exist_ok=True)
    with wave.open(str(OUTPUT / f"{name}.wav"), "wb") as file:
        file.setnchannels(1)
        file.setsampwidth(2)
        file.setframerate(RATE)
        frames = bytearray()
        for value in smooth_loop(values):
            frames.extend(struct.pack("<h", int(max(-1.0, min(1.0, value)) * 32767)))
        file.writeframes(frames)


def generate():
    rng = random.Random(8142026)
    white = noise(rng)
    slow = lowpass(noise(rng), 0.35)
    rain = mix((highpass(white, 700), 0.55), (pulses(rng, 24, 0.025, 1800, 6000), 0.28), (lowpass(noise(rng), 180), 0.2))
    ocean_amp = [0.38 + 0.32 * math.sin(TAU * index / RATE / 6.4) for index in range(COUNT)]
    ocean = [value * ocean_amp[index] for index, value in enumerate(lowpass(noise(rng), 520))]
    ocean = mix((ocean, 1.0), (sine(54), 0.08))
    wind_amp = [0.3 + 0.25 * math.sin(TAU * index / RATE / 4.7) + slow[index] * 3 for index in range(COUNT)]
    wind = [value * max(0.05, wind_amp[index]) for index, value in enumerate(lowpass(noise(rng), 900))]
    birds = pulses(rng, 1.1, 0.16, 1800, 4800)
    forest = mix((lowpass(noise(rng), 240), 0.34), (birds, 0.75), (sine(96), 0.025))
    traffic = lowpass(noise(rng), 320)
    city = mix((traffic, 0.46), (sine(72), 0.11), (sine(118), 0.045), (pulses(rng, 0.22, 0.8, 280, 520), 0.2))
    cafe = mix((lowpass(noise(rng), 1100), 0.24), (pulses(rng, 2.4, 0.04, 450, 1800), 0.35), (sine(132), 0.035))
    fan = mix((sine(62), 0.34), (sine(124), 0.15), (sine(186), 0.07), (lowpass(noise(rng), 700), 0.12))
    white_noise = highpass(noise(rng), 80)
    stream = lowpass(noise(rng), 1500)
    nature = mix((stream, 0.32), (pulses(rng, 1.6, 0.13, 2200, 5200), 0.7), (lowpass(noise(rng), 160), 0.12))
    asmr = mix((lowpass(noise(rng), 420), 0.12), (pulses(rng, 4.2, 0.035, 500, 2600), 0.5), (sine(174), 0.018))
    fire = mix((lowpass(noise(rng), 260), 0.3), (pulses(rng, 9.0, 0.018, 1000, 6500), 0.75))
    space = mix((sine(55), 0.24), (sine(82.5, phase=0.7), 0.16), (sine(110, phase=1.3), 0.08), (lowpass(noise(rng), 80), 0.08))
    thunder = mix((lowpass(noise(rng), 170), 0.35), (sine(42), 0.13), (pulses(rng, 0.16, 2.1, 38, 72), 0.55), (rain, 0.22))
    tracks = {"rain": rain, "ocean": ocean, "wind": wind, "forest": forest, "city": city, "cafe": cafe, "fan": fan, "white_noise": white_noise, "nature": nature, "asmr": asmr, "fire": fire, "space": space, "thunder": thunder}
    for name, values in tracks.items():
        write(name, values)
        print(f"generated {name}.wav")


if __name__ == "__main__":
    generate()
