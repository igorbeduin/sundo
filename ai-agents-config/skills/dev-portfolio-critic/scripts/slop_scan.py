#!/usr/bin/env python3
"""Count textual AI-slop tells in CV or landing-page text (EN + PT).

Usage: slop_scan.py <text_file> [--json]

The output is evidence for reviewers, not a verdict: a hit list with line
numbers plus structural counts. Read references/ai-slop.md for calibration.
"""
import json
import re
import sys
from collections import Counter

BUZZWORDS = [
    # English
    "passionate", "crafting", "seamless", "seamlessly", "cutting-edge", "innovative",
    "leverage", "leveraging", "leveraged", "robust", "elevate", "empower", "unlock",
    "delve", "tapestry", "realm", "journey", "pixel-perfect", "end-to-end",
    "results-driven", "detail-oriented", "dynamic", "synergy", "holistic",
    "game-changer", "world-class", "state-of-the-art", "next-level", "spearheaded",
    "orchestrated", "championed", "meticulous", "transformative", "thrive",
    "digital experiences", "high-quality solutions", "meaningful impact",
    # Portuguese
    "apaixonado", "apaixonada", "soluções inovadoras", "experiências digitais",
    "entregar valor", "agregar valor", "focado em resultados", "focada em resultados",
    "proativo", "proativa", "constante aprendizado", "fora da caixa", "alavancar",
    "robusto", "robusta", "escalável", "escaláveis", "de ponta a ponta", "sinergia",
    "jornada", "mergulhar", "impulsionar", "impulsionei", "desbloquear", "elevar",
    "orquestrei", "liderei", "transformar ideias",
]

STOCK_LINES = [
    r"turn(ing)? ideas into reality", r"bridg(e|ing) the gap between",
    r"where code meets", r"build(ing)? the future", r"let'?s build something",
    r"fast-paced", r"transform(ar|o) ideias em realidade",
    r"vamos construir algo", r"mundo cada vez mais digital",
    r"hi,? i'?m\b", r"olá,? eu sou",
]

STRUCTURES = {
    "not just X, but Y": r"\bnot (just|only|merely)\b[^.\n]{1,60}\bbut\b|\bnão (apenas|só|somente)\b[^.\n]{1,60}\bmas\b",
    "whether you're ...": r"\bwhether you'?re\b|\bseja você\b",
    "rhetorical heading": r"^\s*(why|what|how|por que|o que|como)\b[^\n]{0,60}\?\s*$",
    "bold lead-in label": r"^\s*[-*•]?\s*\*\*[^*\n]{2,40}:\*\*",
    "emoji": "[\U0001F300-\U0001FAFF✨✅⚡⭐]",
    "round percentage": r"\b(10|20|25|30|40|50|60|70|75|80|90|100|200|300)\s?%",
}


def scan(text: str) -> dict:
    lines = text.splitlines()
    low = text.lower()
    hits = []
    for word in BUZZWORDS:
        for m in re.finditer(r"(?<![\w-])" + re.escape(word) + r"(?![\w-])", low):
            hits.append(("buzzword", word, low.count("\n", 0, m.start()) + 1))
    for pat in STOCK_LINES:
        for m in re.finditer(pat, low, flags=re.M):
            hits.append(("stock line", m.group(0), low.count("\n", 0, m.start()) + 1))
    for name, pat in STRUCTURES.items():
        flags = re.M | (re.I if name != "emoji" else 0)
        for m in re.finditer(pat, text, flags=flags):
            hits.append((name, m.group(0).strip()[:60], text.count("\n", 0, m.start()) + 1))

    words = re.findall(r"\w+", text)
    em_dashes = text.count("—")
    triads = len(re.findall(r"\b\w+, \w+,? (and|e) \w+\b", text))
    bullets = [l.strip() for l in lines if re.match(r"^\s*([-*•▪◦]|\d+[.)])\s+", l)]
    openers = Counter(re.sub(r"^\s*([-*•▪◦]|\d+[.)])\s+", "", b).split(" ")[0].lower() for b in bullets if b)
    lengths = [len(b.split()) for b in bullets]
    uniform = None
    if len(lengths) >= 5:
        mean = sum(lengths) / len(lengths)
        var = sum((x - mean) ** 2 for x in lengths) / len(lengths)
        uniform = round((var ** 0.5) / mean, 2) if mean else None

    return {
        "words": len(words),
        "hits": [{"kind": k, "match": m, "line": n} for k, m, n in hits],
        "hit_counts": dict(Counter(k for k, _, _ in hits)),
        "em_dashes": em_dashes,
        "em_dashes_per_1000_words": round(em_dashes * 1000 / max(len(words), 1), 1),
        "triads": triads,
        "bullets": len(bullets),
        "top_bullet_openers": openers.most_common(5),
        "bullet_length_cv": uniform,
        "notes": [
            "bullet_length_cv below ~0.25 with 8+ bullets suggests generated, uniform bullets",
            "em dashes above ~5 per 1000 words are a common generator tell",
            "counts are evidence only; judge clusters with references/ai-slop.md",
        ],
    }


def main() -> None:
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    text = open(sys.argv[1], encoding="utf-8", errors="replace").read()
    result = scan(text)
    if "--json" in sys.argv:
        print(json.dumps(result, ensure_ascii=False, indent=2))
        return
    print(f"words: {result['words']}")
    print(f"em dashes: {result['em_dashes']} ({result['em_dashes_per_1000_words']}/1000 words)")
    print(f"triads: {result['triads']}  bullets: {result['bullets']}  bullet length CV: {result['bullet_length_cv']}")
    print(f"top bullet openers: {result['top_bullet_openers']}")
    print(f"hit counts: {result['hit_counts']}")
    for h in result["hits"]:
        print(f"  L{h['line']:>4}  {h['kind']:<20} {h['match']}")
    for n in result["notes"]:
        print(f"note: {n}")


if __name__ == "__main__":
    main()
