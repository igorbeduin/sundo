#!/usr/bin/env python3
"""Compute the 0-100 scorecard (references/scorecard.md) for one or more variants.

Usage:
  scorecard.py <scores.json> [--previous <prev.json>] [--json]

scores.json:
  {"scale": "v2", "round": "2026-11-28-0600",
   "variants": {
     "S1": {"scores": {"first_screen": 7, ...all 11 keys...},
            "gates": ["broken_primary_link"]},
     ...}}

Prints a table with points per dimension, raw total, gates, final total, band,
verdict and, with --previous, the delta per dimension and total for variants
present in both files. Python 3 standard library only.
"""
import json
import sys

WEIGHTS = {
    "first_screen": 15, "flagship_proof": 15, "case_narrative": 10,
    "positioning_offer": 10, "cta": 10, "copy": 8, "visual_craft": 10,
    "site_behavior": 7, "mobile": 5, "perf_a11y_seo": 5, "authenticity": 5,
}
GATES = {
    "invented_fact": 40, "broken_primary_link": 60, "visible_placeholder": 60,
    "no_contact": 55, "flagship_below_second_screen": 65,
}
SCALES = {"v1", "v2"}


def band(total):
    if total < 50:
        return "Refazer"
    if total < 65:
        return "Corrigir antes de mostrar"
    if total < 80:
        return "Pode mostrar, com melhorias"
    if total < 90:
        return "Forte"
    return "Referência"


def compute(entry):
    scores = entry["scores"]
    missing = set(WEIGHTS) - set(scores)
    extra = set(scores) - set(WEIGHTS)
    if missing or extra:
        raise SystemExit(f"bad keys: missing={sorted(missing)} extra={sorted(extra)}")
    for k, v in scores.items():
        if not isinstance(v, (int, float)) or not 0 <= v <= 10:
            raise SystemExit(f"score out of range: {k}={v!r}")
    gates = entry.get("gates", [])
    unknown = set(gates) - set(GATES)
    if unknown:
        raise SystemExit(f"unknown gates: {sorted(unknown)}")
    points = {k: WEIGHTS[k] * scores[k] / 10 for k in WEIGHTS}
    raw = round(sum(points.values()), 1)
    cap = min([GATES[g] for g in gates], default=100)
    final = round(min(raw, cap), 1)
    low = [k for k, v in scores.items() if v < 6]
    if final < 50:
        verdict = "Refazer"
    elif final >= 80 and not low:
        verdict = "Pronto"
    else:
        verdict = "Corrigir antes"
    return {"points": points, "raw": raw, "gates": gates, "cap": cap,
            "total": final, "band": band(final), "verdict": verdict,
            "below_6": low}


def main(argv):
    if not argv or argv[0] in {"-h", "--help"}:
        print(__doc__)
        return 0
    data = json.load(open(argv[0], encoding="utf-8"))
    if data.get("scale") not in SCALES:
        raise SystemExit("scale must be v1 or v2")
    prev = None
    if "--previous" in argv:
        prev = json.load(open(argv[argv.index("--previous") + 1], encoding="utf-8"))
    out = {name: compute(e) for name, e in data["variants"].items()}
    if "--json" in argv:
        print(json.dumps({"scale": data["scale"], "round": data.get("round"),
                          "results": out}, ensure_ascii=False, indent=2))
        return 0
    names = list(out)
    print(f"scale {data['scale']}  round {data.get('round', '?')}")
    print(f"{'dimension':<20}{'w':>4}" + "".join(f"{n:>12}" for n in names))
    for k, w in WEIGHTS.items():
        row = "".join(f"{data['variants'][n]['scores'][k]:>6}={out[n]['points'][k]:>5.1f}" for n in names)
        print(f"{k:<20}{w:>4}{row}")
    for label, key in (("raw", "raw"), ("cap", "cap"), ("TOTAL", "total")):
        print(f"{label:<24}" + "".join(f"{out[n][key]:>12}" for n in names))
    for n in names:
        r = out[n]
        print(f"{n}: {r['total']} · {r['band']} · {r['verdict']}"
              f" · gates {r['gates'] or '-'} · below 6: {r['below_6'] or '-'}")
    if prev:
        if prev.get("scale") != data["scale"]:
            print(f"note: previous scale {prev.get('scale')} vs {data['scale']}; weights are equal, gates may differ")
        pres = {n: compute(e) for n, e in prev["variants"].items()}
        for n in names:
            if n not in pres:
                continue
            d = {k: data["variants"][n]["scores"][k] - prev["variants"][n]["scores"][k] for k in WEIGHTS}
            moved = ", ".join(f"{k} {v:+g}" for k, v in d.items() if v)
            print(f"delta {n}: total {out[n]['total'] - pres[n]['total']:+.1f} ({moved or 'no dimension changed'})")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
