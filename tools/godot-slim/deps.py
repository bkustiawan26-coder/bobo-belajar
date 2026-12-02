import re
import sys
from pathlib import Path

root = Path(sys.argv[1])
config = (root / "platform/android/java/app/config.gradle").read_text()
versions = dict(re.findall(r"(\w+)\s*:\s*['\"]([^'\"]+)['\"]", config.split("ext.versions", 1)[1].split("]", 1)[0]))
lib = (root / "platform/android/java/lib/build.gradle").read_text()
block = lib.split("dependencies {", 1)[1]
depth = 1
body = []
for ch in block:
    if ch == "{":
        depth += 1
    elif ch == "}":
        depth -= 1
        if depth == 0:
            break
    body.append(ch)
out = []
for line in "".join(body).splitlines():
    m = re.match(r"\s*(implementation|api)\s*\(?\s*['\"]([^'\"]+)['\"]", line)
    if not m:
        continue
    coord = re.sub(r"\$(?:\{)?versions\.(\w+)\}?", lambda v: versions.get(v.group(1), v.group(0)), m.group(2))
    if "$" in coord or coord.count(":") < 2:
        continue
    out.append(coord)
Path(sys.argv[2]).write_text("\n".join(out) + "\n")
print("\n".join(out))
