import json
import re
from pathlib import Path

issue = json.loads(Path("issue.json").read_text())
comments = json.loads(Path("comments.json").read_text())
assert issue["number"] == 2
ordinary = r"([A-Za-z0-9_]+\.lean)\n\x60\x60\x60lean\n(.*?)\n\x60\x60\x60"
details = r"<summary>([A-Za-z0-9_]+\.lean)</summary>\n\n\x60\x60\x60lean\n(.*?)\n\x60\x60\x60"
anchors = [
    (issue, ordinary, {"Triples.lean", "Bridge.lean", "CheckGap.lean"}),
    (next(q for q in comments if q["id"] == 8111287188), ordinary,
     {"Prefix.lean"} | {f"Range{i}.lean" for i in (0,15,30,45,60,75)}),
    (next(q for q in comments if q["id"] == 8129271730), details,
     {f"Extension{i}.lean" for i in range(6)}),
]
for record, pattern, expected in anchors:
    got = {}
    for name, body in re.findall(pattern,record["body"],re.S):
        if name in expected:
            assert name not in got
            got[name] = body + "\n"
    assert got.keys() == expected
    for name,text in got.items():
        Path(name).write_text(text)
