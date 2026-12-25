#!/usr/bin/env python3
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

ROOT = Path(__file__).resolve().parent
OUTPUT = ROOT / "Shader-Thap-Cam-hiiro_MC-Iteration-3.2.2.zip"
TEXT_METADATA = {"README.md", "CREDITS.md", "CHANGELOG-3.2.0.md",
                 "CROSS_MOD_COMPATIBILITY.md"}


def build() -> Path:
    with ZipFile(OUTPUT, "w", ZIP_DEFLATED) as archive:
        for path in sorted(ROOT.rglob("*")):
            if not path.is_file():
                continue
            relative = path.relative_to(ROOT)
            if ".git" in relative.parts:
                continue
            if relative.as_posix() == "build_shaderpack.py":
                continue
            if relative.as_posix() == OUTPUT.name:
                continue
            name = relative.as_posix()
            arcname = name if name in TEXT_METADATA else "shaders/" + name
            archive.write(path, arcname)

        archive.writestr(
            "INSTALL.txt",
            "Shader Thap Cam cua hiiro_MC - Iteration 3.2.2\n\n"
            "Do not extract this ZIP. Put it in .minecraft/shaderpacks.\n"
            "Vitrail: Minecraft 26.2/26.3, Vulkan backend, select this pack.\n"
            "OptiFine/Iris: OpenGL backend, select this pack.\n"
            "Start with POTATO or LOW on weak hardware.\n",
        )
    return OUTPUT


if __name__ == "__main__":
    print(build())
