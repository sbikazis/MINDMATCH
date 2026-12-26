from pathlib import Path
from PIL import Image

ROOT = Path("assets/images")
MAX_EDGE = 1600
QUALITY = 78

def main():
    files = sorted(ROOT.rglob("*.webp"))
    before = sum(path.stat().st_size for path in files)
    processed = 0

    for path in files:
        with Image.open(path) as source:
            image = source.copy()
            image.thumbnail((MAX_EDGE, MAX_EDGE), Image.Resampling.LANCZOS)
            if image.mode not in ("RGB", "RGBA"):
                image = image.convert("RGBA" if "A" in image.getbands() else "RGB")
            image.save(path, "WEBP", quality=QUALITY, method=6)
            processed += 1

    after = sum(path.stat().st_size for path in files)
    print(f"Optimized {processed} WebP images: {before / 1048576:.1f} MiB -> {after / 1048576:.1f} MiB")

if __name__ == "__main__":
    main()
