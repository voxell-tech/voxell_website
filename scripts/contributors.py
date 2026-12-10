#!/usr/bin/env python3
"""Writes data/contributors.typ: everyone who has contributed to a public
voxell-tech repository (forks and archived repos left out), most
contributions first. Needs the GitHub CLI, logged in.

    python3 scripts/contributors.py

The deploy workflow runs it every Monday, before building the site. The
committed file is the fallback for when GitHub can't answer.
"""

import json
import subprocess
from pathlib import Path

ORG = "voxell-tech"


def gh(path):
    out = subprocess.run(
        ["gh", "api", "--paginate", path], capture_output=True, text=True, check=True
    ).stdout
    # --paginate prints one JSON array per page.
    pages, dec, i = [], json.JSONDecoder(), 0
    while i < len(out):
        page, i = dec.raw_decode(out, i)
        pages.append(page)
        while i < len(out) and out[i].isspace():
            i += 1
    return [x for page in pages for x in page]


total = {}
for repo in gh(f"orgs/{ORG}/repos?type=public&per_page=100"):
    if repo["fork"] or repo["archived"]:
        continue
    for c in gh(f"repos/{ORG}/{repo['name']}/contributors?per_page=100"):
        if c["type"] != "User":  # bots
            continue
        who = total.setdefault(c["login"], {"id": c["id"], "n": 0})
        who["n"] += c["contributions"]

people = sorted(total.items(), key=lambda kv: (-kv[1]["n"], kv[0].lower()))
lines = "".join(
    f'  (login: "{login}", id: {p["id"]}),\n' for login, p in people
)
Path(__file__).parent.parent.joinpath("data/contributors.typ").write_text(
    "// Everyone who has contributed to a voxell-tech repository, most\n"
    "// contributions first. Written by scripts/contributors.py.\n\n"
    f"#let contributors = (\n{lines})\n"
)
print(len(people), "contributors")
