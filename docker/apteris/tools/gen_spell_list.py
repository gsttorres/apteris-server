#!/usr/bin/env python3
"""Regera a lista de spells de docker/apteris/scripts/spells/spells_by_level.lua
a partir de data/scripts/spells. Rodar na raiz do fonte:
    python3 docker/apteris/tools/gen_spell_list.py
"""
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parents[3]
SPELLS = ROOT / "data/scripts/spells"
TARGET = ROOT / "docker/apteris/scripts/spells/spells_by_level.lua"


def field(text, name):
    found = re.findall(r'^\s*spell:%s\("(.+?)"' % name, text, re.M)
    if len(found) != 1:
        raise SystemExit(f"esperava um spell:{name}, achei {found}")
    return found[0]


rows = []
for path in sorted(SPELLS.rglob("*.lua")):
    if path.name.startswith("#"):  # desativado no Canary
        continue
    text = path.read_text(encoding="utf-8")
    if "needLearn(true)" in text:  # Wheel, santuarios do monk e monstros
        continue
    vocations = {v.lower() for v in re.findall(r'"([a-z ]+)(?:;true)?"', " ".join(re.findall(r"spell:vocation\((.+?)\)", text)))}
    for base, promoted in (("sorcerer", "master sorcerer"), ("druid", "elder druid"), ("paladin", "royal paladin"), ("knight", "elite knight"), ("monk", "exalted monk")):
        if (base in vocations) != (promoted in vocations):
            print(f"aviso: {path.name}: so para {sorted(vocations & {base, promoted})}")
    level = re.search(r"spell:level\((\d+)\)", text)
    rows.append((int(level.group(1)) if level else 0, field(text, "name"), field(text, "words")))

rows.sort()
names = [r[1].lower() for r in rows]
dups = {n for n in names if names.count(n) > 1}
if dups:
    raise SystemExit(f"nomes repetidos: {dups}")

body = "local SPELLS = {\n" + "".join(f'\t{{ "{n}", "{w}" }}, -- {l}\n' for l, n, w in rows) + "}\n"
src = TARGET.read_text(encoding="utf-8")
new = re.sub(r"(-- BEGIN GENERATED\n).*?(-- END GENERATED)", lambda m: m[1] + body + m[2], src, flags=re.S)
TARGET.write_text(new, encoding="utf-8", newline="\n")
print(f"{len(rows)} spells")
