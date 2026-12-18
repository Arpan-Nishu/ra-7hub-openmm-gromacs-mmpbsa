#!/usr/bin/env python3
"""Merge individual hub summary.json files into a master JSON and CSV report."""
import json
import os
from pathlib import Path
import pandas as pd

ROOT_DIR = Path(__file__).resolve().parent.parent
OUT_DIR = Path(os.environ.get("RA_MD_OUT_DIR", str(ROOT_DIR / "outputs" / "md_100ns")))

summaries = []
for p in sorted(OUT_DIR.glob("*/summary.json")):
    summaries.append(json.loads(p.read_text()))

if not summaries:
    print("No completed summary.json files found in", OUT_DIR)
    raise SystemExit(1)

(OUT_DIR / "all_7_hubs_md_summary.json").write_text(json.dumps(summaries, indent=2))
df = pd.DataFrame(summaries)
df.to_csv(OUT_DIR / "all_7_hubs_md_summary.csv", index=False)
print(df.to_string(index=False))
print(f"\nSaved master reports ({len(summaries)} hubs) to:", OUT_DIR)
