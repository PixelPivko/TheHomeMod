"""Builds the release archives: python build.py

Every archive has the same code. Only the language in config.cfg and the guide differ.
"""
import json
import re
import zipfile
from pathlib import Path

ROOT = Path(__file__).parent
SOURCE = ROOT / "release"
LOADER = SOURCE / "the_home_mod"
LANGUAGES = ("en", "ru", "de", "es")


def check_translations():
    code = (LOADER / "loader.gd").read_text("utf-8")
    phrases = {p.replace('\\"', '"') for p in re.findall(r'_t\("((?:[^"\\]|\\.)*)"\)', code)}
    for path in sorted((LOADER / "lang").glob("*.json")):
        translation = json.loads(path.read_text("utf-8"))
        if set(translation) != phrases:
            raise SystemExit(f"{path.name}: different phrases {set(translation) ^ phrases}")
        for source, text in translation.items():
            if re.findall("%[sd]", source) != re.findall("%[sd]", text):
                raise SystemExit(f"{path.name}: wrong placeholders in {text!r}")


def build(language, version):
    target = ROOT / "dist" / f"TheHomeMod-{version}-{language.upper()}.zip"
    target.parent.mkdir(exist_ok=True)
    with zipfile.ZipFile(target, "w", zipfile.ZIP_DEFLATED) as archive:
        archive.write(SOURCE / "override.cfg", "override.cfg")
        archive.write(ROOT / "docs" / f"README_{language}.md", "the_home_mod/README.md")
        for path in sorted(p for p in LOADER.rglob("*") if p.is_file()):
            name = path.relative_to(SOURCE).as_posix()
            if path.name == "config.cfg":
                archive.writestr(name, path.read_text("utf-8").replace('language="en"', f'language="{language}"'))
            else:
                archive.write(path, name)
    print(target.name)


check_translations()
version = re.search(r'LOADER_VERSION := "(.+?)"', (LOADER / "loader.gd").read_text("utf-8"))[1]
for language in LANGUAGES:
    build(language, version)
