"""Copy the screenshots out of an xcresult attachment export.

Usage: python3 .github/collect-screenshots.py <attachments-dir> <output-dir>

`xcrun xcresulttool export attachments` writes the files plus a
manifest.json that maps each exported file to its attachment name.
"""

import json
import os
import re
import shutil
import sys

# xcresulttool names each exported file like "02-home_0_<UUID>.png".
EXPORTED_SUFFIX = re.compile(r"_\d+_[0-9A-Fa-f-]{36}(\.png)$")


def main() -> int:
    src = sys.argv[1] if len(sys.argv) > 1 else ""
    out = sys.argv[2] if len(sys.argv) > 2 else "screenshots"
    os.makedirs(out, exist_ok=True)

    if not os.path.isdir(src):
        print(f"No attachments folder at {src}")
        return 1

    manifest_path = os.path.join(src, "manifest.json")
    copied = []

    if os.path.exists(manifest_path):
        with open(manifest_path) as handle:
            manifest = json.load(handle)
        for entry in manifest:
            for item in entry.get("attachments", []):
                exported = item.get("exportedFileName")
                if not exported:
                    continue
                name = item.get("suggestedHumanReadableName") or exported
                name = EXPORTED_SUFFIX.sub(r"\1", name)
                if not name.lower().endswith(".png"):
                    name += ".png"
                shutil.copyfile(os.path.join(src, exported), os.path.join(out, name))
                copied.append(name)
    else:
        for name in sorted(os.listdir(src)):
            if name.lower().endswith(".png"):
                shutil.copyfile(os.path.join(src, name), os.path.join(out, name))
                copied.append(name)

    print("Screenshots:", sorted(copied))
    return 0 if copied else 1


if __name__ == "__main__":
    sys.exit(main())
