#!/usr/bin/env python3
"""Gera o ícone do Estoque da Casa: casinha branca com check sobre fundo verde.

Os arquivos gerados (mipmaps Android, windows/icon.png e windows/icon.ico)
não são versionados: os scripts de build chamam este script quando eles
faltam. Requer Pillow (pip install -r scripts/requirements.txt).
"""
import os
import sys

try:
    from PIL import Image, ImageDraw
except ImportError:
    sys.exit("ERRO: Pillow não instalado. Rode: pip install -r scripts/requirements.txt")

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
S = 1024

def draw_icon(size=S):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    u = size / 1024.0
    # fundo arredondado verde
    d.rounded_rectangle([0, 0, size - 1, size - 1], radius=int(200 * u), fill=(30, 122, 79, 255))
    # telhado
    w = int(74 * u)
    d.line([(232 * u, 470 * u), (512 * u, 238 * u), (792 * u, 470 * u)],
           fill=(255, 255, 255, 255), width=w, joint="curve")
    # paredes
    d.line([(320 * u, 430 * u), (320 * u, 790 * u), (704 * u, 790 * u), (704 * u, 430 * u)],
           fill=(255, 255, 255, 255), width=w, joint="curve")
    # check
    d.line([(428 * u, 628 * u), (492 * u, 692 * u), (612 * u, 548 * u)],
           fill=(255, 255, 255, 255), width=int(66 * u), joint="curve")
    return img

def main():
    base = draw_icon()
    # Android mipmaps
    densities = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
    for name, px in densities.items():
        folder = os.path.join(ROOT, "android", "res", f"mipmap-{name}")
        os.makedirs(folder, exist_ok=True)
        base.resize((px, px), Image.LANCZOS).save(os.path.join(folder, "ic_launcher.png"))
    # Windows .ico + png
    win = os.path.join(ROOT, "windows")
    os.makedirs(win, exist_ok=True)
    base.resize((512, 512), Image.LANCZOS).save(os.path.join(win, "icon.png"))
    base.save(os.path.join(win, "icon.ico"),
              sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])
    print("ícones gerados")

if __name__ == "__main__":
    main()
