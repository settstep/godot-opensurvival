from pathlib import Path

ROOT = Path(".")
OUTPUT_FILE = "project_dump.txt"
MAX_FILE_SIZE = 1024 * 1024 # 1 MB

IGNORE_DIRS = {
    ".git",
    ".godot",
    ".import",
    "__pycache__"
}

IGNORE_EXTENSIONS = {
    ".import"
}

with open(OUTPUT_FILE, "w", encoding="utf-8") as out:

    out.write(f"root: {ROOT.resolve().name}\n\n")

    for path in sorted(ROOT.rglob("*")):

        relative_path = path.relative_to(ROOT)

        if any(part in IGNORE_DIRS for part in relative_path.parts):
            continue

        if path.is_dir():
            out.write(f"folder: {relative_path}\n\n")
            continue

        if path.suffix in IGNORE_EXTENSIONS:
            continue

        if path.stat().st_size > MAX_FILE_SIZE:
            out.write(
                f"file: {relative_path}\n"
                "[SKIPPED - FILE TOO LARGE]\n"
                f"\nEOF {relative_path}\n\n"
            )
            continue

        out.write(f"file: {relative_path}\n")

        try:
            content = path.read_text(
                encoding="utf-8",
                errors="replace"
            )

            out.write(content)

        except Exception as e:
            out.write(f"[ERROR READING FILE: {e}]")

        out.write(f"\n\nEOF {relative_path}\n\n")