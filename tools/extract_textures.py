import os
from PIL import Image, ImageEnhance, ImageOps

SRC = "/tmp/arena-coding-uploads"
OUT = "assets/textures"

DIRS = [
    "assets/textures/walls",
    "assets/textures/floors",
    "assets/textures/furniture",
    "assets/textures/kitchen",
    "assets/textures/bathroom",
    "assets/textures/doors",
    "assets/textures/fabrics",
    "assets/textures/decorations",
    "assets/textures/windows",
    "assets/models/furniture",
    "assets/models/appliances",
    "assets/models/decorations",
    "assets/materials",
]
for d in DIRS:
    os.makedirs(d, exist_ok=True)

def load(name):
    return Image.open(os.path.join(SRC, name)).convert("RGB")

def crop_norm(img, l, t, r, b, out_size=(512, 512), seamless=False):
    w, h = img.size
    c = img.crop((int(w * l), int(h * t), int(w * r), int(h * b)))
    c = c.resize(out_size, Image.Resampling.LANCZOS)
    if seamless:
        # Мягкий зеркальный тайлинг 2x2 для бесшовности
        sw, sh = out_size[0] // 2, out_size[1] // 2
        q = c.resize((sw, sh), Image.Resampling.LANCZOS)
        tile = Image.new("RGB", out_size)
        tile.paste(q, (0, 0))
        tile.paste(ImageOps.mirror(q), (sw, 0))
        tile.paste(ImageOps.flip(q), (0, sh))
        tile.paste(ImageOps.mirror(ImageOps.flip(q)), (sw, sh))
        c = tile
    c = ImageEnhance.Contrast(c).enhance(1.06)
    return c

count = 0
def save(img, rel):
    global count
    path = os.path.join(OUT, rel)
    img.save(path, quality=92)
    count += 1
    print("Saved:", path, img.size)

p1 = load("photo_1_2026-12-19_14-27-14.jpg")   # туалет
p2 = load("photo_2_2026-12-19_14-27-14.jpg")   # ванная
p4 = load("photo_4_2026-12-19_14-27-14.jpg")   # гостиная (лошадь, ламинат, диван)
p9 = load("photo_9_2026-12-19_14-27-14.jpg")   # спальня 1 (зелёный плед, коврик с котами)
p10 = load("photo_10_2026-12-19_14-27-14.jpg") # спальня 1 (розовые шторы, коробка tuvio)
p12 = load("photo_12_2026-12-19_14-27-14.jpg") # прихожая (диагональная плитка, шкаф)
p15 = load("photo_15_2026-12-19_14-27-14.jpg") # двустворчатые двери
p16 = load("photo_16_2026-12-19_14-27-14.jpg") # кухня (плитка, скатерть)
p17 = load("photo_17_2026-12-19_14-27-14.jpg") # кухня (гарнитур)
p18 = load("photo_18_2026-12-19_14-27-14.jpg") # спальня 2 (обои, шторы)
p7 = load("photo_7_2026-12-19_14-27-14.jpg")   # балкон (вагонка)

# Стены / обои (бесшовные фрагменты без людей)
save(crop_norm(p4, 0.02, 0.25, 0.24, 0.45, (512, 512), True), "walls/living_wallpaper.png")
save(crop_norm(p9, 0.65, 0.16, 0.92, 0.36, (512, 512), True), "walls/bedroom1_wallpaper.png")
save(crop_norm(p18, 0.04, 0.20, 0.32, 0.38, (512, 512), True), "walls/bedroom2_wallpaper.png")
save(crop_norm(p7, 0.04, 0.62, 0.30, 0.85, (512, 512), True), "walls/balcony_wood.png")

# Полы
save(crop_norm(p12, 0.35, 0.62, 0.72, 0.90, (512, 512), True), "floors/hallway_tile.png")
save(crop_norm(p4, 0.40, 0.72, 0.78, 0.96, (512, 512), True), "floors/living_laminate.png")
save(crop_norm(p9, 0.18, 0.68, 0.34, 0.88, (512, 512), True), "floors/bedroom_laminate.png")
save(crop_norm(p16, 0.15, 0.65, 0.50, 0.92, (512, 512), True), "floors/kitchen_tile.png")
save(crop_norm(p1, 0.30, 0.75, 0.62, 0.96, (512, 512), True), "floors/toilet_tile.png")
save(crop_norm(p2, 0.45, 0.78, 0.82, 0.98, (512, 512), True), "floors/bathroom_tile.png")

# Ванная и туалет
save(crop_norm(p1, 0.06, 0.22, 0.26, 0.52, (512, 512), True), "bathroom/toilet_wall_beige.png")
save(crop_norm(p1, 0.68, 0.58, 0.88, 0.82, (512, 512), True), "bathroom/toilet_wall_brown.png")
save(crop_norm(p2, 0.20, 0.54, 0.44, 0.62, (512, 512), True), "bathroom/bath_border_blue.png")

# Двери
save(crop_norm(p15, 0.12, 0.24, 0.46, 0.72, (512, 1024), False), "doors/interior_wood_door.png")
save(crop_norm(p12, 0.51, 0.32, 0.68, 0.60, (512, 1024), False), "doors/entry_dark_door.png")

# Кухня
save(crop_norm(p17, 0.70, 0.28, 0.94, 0.46, (512, 512), True), "kitchen/cabinet_wood.png")
save(crop_norm(p16, 0.56, 0.12, 0.94, 0.48, (512, 512), True), "kitchen/kitchen_wall_tile.png")
save(crop_norm(p16, 0.64, 0.64, 0.98, 0.92, (512, 512), True), "fabrics/kitchen_tablecloth.png")

# Ткани и декор
save(crop_norm(p9, 0.45, 0.62, 0.88, 0.86, (512, 512), True), "fabrics/green_blanket.png")
save(crop_norm(p10, 0.22, 0.18, 0.36, 0.46, (512, 512), True), "fabrics/pink_curtain.png")
save(crop_norm(p4, 0.25, 0.25, 0.44, 0.52, (512, 1024), False), "decorations/horse_painting.png")
save(crop_norm(p9, 0.44, 0.87, 0.94, 0.99, (512, 512), False), "decorations/cat_rug.png")
save(crop_norm(p10, 0.76, 0.62, 0.98, 0.86, (512, 512), False), "decorations/tuvio_box.png")

print("Total extracted real textures:", count)
