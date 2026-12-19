import os
import math
import wave
import struct
import random

os.makedirs("textures", exist_ok=True)
os.makedirs("audio", exist_ok=True)

try:
    from PIL import Image, ImageDraw
    HAS_PIL = True
except ImportError:
    HAS_PIL = False

def save_wav(path, samples, sample_rate=22050):
    with wave.open(path, "w") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sample_rate)
        data = struct.pack("<" + "h" * len(samples), *[max(-32767, min(32767, int(s * 32767))) for s in samples])
        wf.writeframes(data)

def gen_audio():
    sr = 22050
    rng = random.Random(42)

    # Шаг по плитке
    s = []
    for i in range(int(sr * 0.14)):
        t = i / sr
        env = math.exp(-t * 38.0)
        val = (math.sin(2 * math.pi * 180 * t) * 0.5 + (rng.random() * 2 - 1) * 0.4) * env * 0.55
        s.append(val)
    save_wav("audio/step_tile.wav", s, sr)

    # Шаг по ламинату
    s = []
    for i in range(int(sr * 0.16)):
        t = i / sr
        env = math.exp(-t * 28.0)
        val = (math.sin(2 * math.pi * 115 * t) * 0.65 + (rng.random() * 2 - 1) * 0.22) * env * 0.45
        s.append(val)
    save_wav("audio/step_wood.wav", s, sr)

    # Щелчок выключателя
    s = []
    for i in range(int(sr * 0.06)):
        t = i / sr
        env = math.exp(-t * 95.0)
        val = ((rng.random() * 2 - 1) * 0.8 + math.sin(2 * math.pi * 920 * t) * 0.4) * env * 0.6
        s.append(val)
    save_wav("audio/switch.wav", s, sr)

    # Открытие двери / скрип
    s = []
    for i in range(int(sr * 0.35)):
        t = i / sr
        env = math.sin(math.pi * t / 0.35)
        freq = 210 + 90 * math.sin(t * 14.0)
        val = (math.sin(2 * math.pi * freq * t) * 0.3 + (rng.random() * 2 - 1) * 0.08) * env * 0.35
        s.append(val)
    save_wav("audio/door.wav", s, sr)

    # Дверца холодильника
    s = []
    for i in range(int(sr * 0.22)):
        t = i / sr
        env = math.exp(-t * 18.0)
        val = (math.sin(2 * math.pi * 95 * t) * 0.7 + (rng.random() * 2 - 1) * 0.25) * env * 0.45
        s.append(val)
    save_wav("audio/fridge_door.wav", s, sr)

    # Шум воды (короткая петля)
    s = []
    prev = 0.0
    for i in range(int(sr * 1.5)):
        n = (rng.random() * 2 - 1)
        prev = prev * 0.65 + n * 0.35
        s.append(prev * 0.28)
    save_wav("audio/water.wav", s, sr)

    # Гул холодильника
    s = []
    for i in range(int(sr * 2.0)):
        t = i / sr
        val = (math.sin(2 * math.pi * 50 * t) * 0.5 + math.sin(2 * math.pi * 100 * t) * 0.25) * 0.08
        s.append(val)
    save_wav("audio/fridge_hum.wav", s, sr)

def gen_textures():
    if not HAS_PIL:
        print("PIL not installed, skipping PNG texture generation")
        return

    rng = random.Random(101)
    size = 512

    # 1. Плитка прихожей (коричневая диагональная с бежевым узором)
    img = Image.new("RGB", (size, size), (140, 74, 34))
    d = ImageDraw.Draw(img)
    step = 128
    for y in range(-step, size + step, step):
        for x in range(-step, size + step, step):
            pts = [(x, y - step // 2), (x + step // 2, y), (x, y + step // 2), (x - step // 2, y)]
            d.polygon(pts, fill=(148, 79, 36), outline=(102, 54, 24))
            inner = [(x, y - step // 4), (x + step // 4, y), (x, y + step // 4), (x - step // 4, y)]
            d.polygon(inner, outline=(218, 185, 138))
            inner2 = [(x, y - step // 8), (x + step // 8, y), (x, y + step // 8), (x - step // 8, y)]
            d.polygon(inner2, fill=(165, 92, 46), outline=(228, 198, 154))
    img.save("textures/hallway_tile.png")

    # 2. Ламинат гостиной (серо-коричневый)
    img = Image.new("RGB", (size, size), (132, 122, 108))
    d = ImageDraw.Draw(img)
    plank_h = 64
    for row in range(size // plank_h):
        y0 = row * plank_h
        offset = (row % 2) * 128
        for col in range(-1, 3):
            x0 = col * 256 + offset
            shade = rng.randint(-12, 12)
            c = (132 + shade, 122 + shade, 108 + shade)
            d.rectangle([x0, y0, x0 + 255, y0 + plank_h - 1], fill=c, outline=(96, 88, 78))
            for _ in range(18):
                ly = y0 + rng.randint(4, plank_h - 5)
                d.line([x0 + 4, ly, x0 + 250, ly], fill=(c[0] - 10, c[1] - 10, c[2] - 8), width=1)
    img.save("textures/laminate_living.png")

    # 3. Ламинат спальни (рыжий тёплый)
    img = Image.new("RGB", (size, size), (176, 128, 72))
    d = ImageDraw.Draw(img)
    for row in range(size // plank_h):
        y0 = row * plank_h
        offset = (row % 2) * 128
        for col in range(-1, 3):
            x0 = col * 256 + offset
            shade = rng.randint(-12, 12)
            c = (176 + shade, 128 + shade, 72 + shade)
            d.rectangle([x0, y0, x0 + 255, y0 + plank_h - 1], fill=c, outline=(132, 92, 48))
            for _ in range(16):
                ly = y0 + rng.randint(4, plank_h - 5)
                d.line([x0 + 4, ly, x0 + 250, ly], fill=(c[0] - 12, c[1] - 10, c[2] - 8), width=1)
    img.save("textures/laminate_warm.png")

    # 4. Плитка кухни (бежевая квадратная)
    img = Image.new("RGB", (size, size), (212, 198, 174))
    d = ImageDraw.Draw(img)
    t = 64
    for y in range(0, size, t):
        for x in range(0, size, t):
            sh = rng.randint(-8, 8)
            d.rectangle([x, y, x + t - 1, y + t - 1], fill=(212 + sh, 198 + sh, 174 + sh), outline=(170, 156, 134))
            if (x // t + y // t) % 7 == 0:
                d.ellipse([x + 22, y + 22, x + 42, y + 42], fill=(168, 92, 74), outline=(112, 82, 54))
    img.save("textures/kitchen_tile.png")

    # 5. Плитка туалета (коричневый низ / бежевый верх)
    img = Image.new("RGB", (size, size), (168, 108, 72))
    d = ImageDraw.Draw(img)
    for y in range(0, size, 64):
        for x in range(0, size, 64):
            sh = rng.randint(-10, 10)
            d.rectangle([x, y, x + 63, y + 63], fill=(168 + sh, 108 + sh, 72 + sh), outline=(130, 82, 52))
    img.save("textures/toilet_tile_brown.png")

    # 6. Плитка ванной (тёмно-сине-серый пол)
    img = Image.new("RGB", (size, size), (72, 86, 102))
    d = ImageDraw.Draw(img)
    for y in range(0, size, 128):
        for x in range(0, size, 128):
            sh = rng.randint(-8, 8)
            d.rectangle([x, y, x + 127, y + 127], fill=(72 + sh, 86 + sh, 102 + sh), outline=(52, 62, 74))
    img.save("textures/bathroom_floor.png")

    # 7. Скатерть на кухне (красная с гранатами)
    img = Image.new("RGB", (size, size), (186, 48, 52))
    d = ImageDraw.Draw(img)
    for y in range(0, size, 128):
        for x in range(0, size, 128):
            d.rectangle([x + 6, y + 6, x + 122, y + 122], outline=(235, 224, 206), width=3)
            d.ellipse([x + 36, y + 36, x + 92, y + 92], fill=(154, 28, 36), outline=(232, 212, 180), width=2)
            d.ellipse([x + 54, y + 26, x + 74, y + 40], fill=(154, 28, 36))
    img.save("textures/tablecloth.png")

    # 8. Картина с чёрной лошадью (гостиная)
    img = Image.new("RGB", (size, size), (195, 198, 202))
    d = ImageDraw.Draw(img)
    # Светло-серый туманный фон
    for y in range(size):
        g = int(175 + 45 * math.sin(y / size * math.pi))
        d.line([0, y, size, y], fill=(g, g, g))
    # Силуэт лошади по центру
    d.ellipse([170, 150, 340, 420], fill=(22, 22, 24))
    d.ellipse([210, 95, 300, 220], fill=(28, 28, 30))
    d.polygon([(220, 105), (205, 65), (235, 95)], fill=(20, 20, 22))
    d.polygon([(290, 105), (305, 65), (275, 95)], fill=(20, 20, 22))
    # Грива
    for i in range(18):
        ox = rng.randint(155, 345)
        d.line([255, 130, ox, rng.randint(230, 340)], fill=(18, 18, 20), width=6)
    # Белая отметина на морде
    d.polygon([(250, 145), (262, 145), (258, 215), (252, 215)], fill=(215, 215, 215))
    img.save("textures/horse_painting.png")

    # 9. Коврик с котами (Спальня 1)
    img = Image.new("RGB", (size, size), (222, 178, 194))
    d = ImageDraw.Draw(img)
    colors = [(236, 204, 178), (218, 142, 162), (186, 178, 172), (242, 232, 214)]
    idx = 0
    for y in range(0, size, 128):
        for x in range(0, size, 128):
            c = colors[idx % len(colors)]
            idx += 1
            d.rectangle([x + 4, y + 4, x + 124, y + 124], fill=c, outline=(72, 58, 52), width=3)
            d.ellipse([x + 34, y + 44, x + 46, y + 56], fill=(40, 32, 30))
            d.ellipse([x + 82, y + 44, x + 94, y + 56], fill=(40, 32, 30))
            d.polygon([(x + 56, y + 66), (x + 72, y + 66), (x + 64, y + 76)], fill=(198, 96, 108))
    img.save("textures/cat_rug.png")

if __name__ == "__main__":
    gen_audio()
    gen_textures()
    print("Assets generated successfully.")
