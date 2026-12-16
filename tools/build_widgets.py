"""Bundle versioned Lua APIs into standalone Project Manager Next widgets."""
import hashlib
import json
from pathlib import Path
import re
import sys


ROOT = Path(__file__).resolve().parents[1]
IMPORT = re.compile(r"-- @api ([a-z][a-z0-9-]*)@([1-9][0-9]*) as ([A-Za-z_][A-Za-z0-9_]*)")
FILENAME = re.compile(r"[a-z0-9][a-z0-9_-]{0,59}\.lua")
MAX_BYTES = 64 * 1024


def bundle(source):
    lines = source.read_text(encoding="utf-8-sig").splitlines(keepends=True)
    source_digest = hashlib.sha256("".join(lines).encode("utf-8")).hexdigest()
    output = [f"-- PM widget API source: {source.stem} {source_digest}\n"]
    aliases = set()
    directives = []
    # Imports form a header before the widget's Lua code.
    for index, line in enumerate(lines):
        header = line.strip()
        if not header or (header.startswith("--") and not header.startswith("-- @api")):
            output.append(line)
            continue
        if not header.startswith("-- @api"):
            break
        match = IMPORT.fullmatch(header)
        if match is None:
            raise ValueError(f"{source.name}:{index + 1}: use -- @api name@version as alias")
        name, version, alias = match.groups()
        if alias in aliases:
            raise ValueError(f"{source.name}:{index + 1}: duplicate alias {alias}")
        aliases.add(alias)
        directives.append(f"-- @api {name}@{version} as {alias}\n")
        module = ROOT / "api" / name / f"{version}.lua"
        if not module.is_file():
            raise ValueError(f"{source.name}:{index + 1}: missing API {name}@{version}")
        lua = module.read_text(encoding="utf-8-sig").rstrip()
        output.append(f"local {alias} = (function()\n{lua}\nend)()\n")
    else:
        index = len(lines)

    output.extend(lines[index:])
    package = "".join([output[0], *directives, *output[1:]]).encode("utf-8")
    if len(package) > MAX_BYTES:
        raise ValueError(f"{source.name}: bundled widget exceeds 64 KiB")
    return package, source_digest


def main():
    packages = {}
    for source in sorted((ROOT / "widget-source").glob("*.lua")):
        if not FILENAME.fullmatch(source.name):
            raise ValueError(f"Invalid widget filename: {source.name}")
        packages[source.with_suffix(".pmwidget").name] = bundle(source)
    if not packages:
        raise ValueError("Add a .lua file under widget-source/")
    destination = ROOT / "dist"
    destination.mkdir(exist_ok=True)
    feed = ROOT / "update-feed"
    feed.mkdir(exist_ok=True)
    entries = []
    for name, (package, source_digest) in packages.items():
        (destination / name).write_bytes(package)
        checksum = hashlib.sha256(package).hexdigest()
        filename = f"{checksum}.pmwidget"
        (feed / filename).write_bytes(package)
        entries.append({
            "name": Path(name).stem,
            "sourceSha256": source_digest,
            "sha256": checksum,
        })
        print(f"Built dist/{name}")

    manifest = json.dumps({"formatVersion": 1, "packages": entries}, indent=2) + "\n"
    if len(manifest.encode("utf-8")) > MAX_BYTES:
        raise ValueError("Widget update feed exceeds 64 KiB")
    (feed / "index.json").write_text(manifest, encoding="utf-8", newline="\n")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError) as error:
        sys.exit(str(error))
