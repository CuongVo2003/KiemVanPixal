"""Package the offline demo and source archives after a successful Godot export."""
from pathlib import Path
from subprocess import check_output
from zipfile import ZipFile, ZIP_DEFLATED

def bundle(name, root, files):
    path = Path("build", name + ".zip")
    with ZipFile(path, "w", compression=ZIP_DEFLATED) as z:
        for entry in files:
            z.write(root / entry, entry)
    with ZipFile(path) as z:
        assert z.testzip() is None
        print(path, len(z.namelist()), "files", path.stat().st_size, "bytes")

if __name__ == "__main__":
    bundle("KiemVan-Windows-x64", Path("build/Windows"), [
        "KiemVan.exe", "KiemVan.pck", "Godot-LICENSES.txt", "HUONG-DAN.txt"
    ])
    names = check_output(["git", "ls-files", "-coz", "--exclude-standard"]).decode().split("\0")
    files = [p for p in names if p.startswith(("game/", "art/", "tests/", "source/"))
             or p in {".gitignore", "project.godot", "export_presets.cfg", "README.md", "HUONG-DAN.txt"}]
    bundle("KiemVan-Source", Path("."), sorted(set(files)))
