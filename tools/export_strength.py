"""Export the strength probabilities calculated by manual.typ."""

import argparse
import csv
import io
import json
import math
from pathlib import Path
import subprocess


ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "data" / "strength.csv"


def render_csv():
    result = subprocess.run(
        [
            "typst", "eval", "--input", "export-strength=true",
            '{import "manual.typ": strength-distributions; strength-distributions}',
        ],
        cwd=ROOT, check=True, stdout=subprocess.PIPE,
    )
    rows = json.loads(result.stdout)
    scores = sorted({int(key) for row in rows for key in row})
    columns = [str(score) for score in range(scores[0], scores[-1] + 1)]
    output = io.StringIO()
    writer = csv.writer(output, lineterminator="\n")
    writer.writerow(["level", *columns])
    for level, row in enumerate(rows, 1):
        values = [row.get(key, 0) for key in columns]
        if not all(0 <= p <= 1 for p in values) or abs(math.fsum(values) - 1) > 1e-12:
            raise ValueError(f"Invalid probability distribution at level {level}")
        writer.writerow([level, *values])
    return output.getvalue()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Compare without writing")
    args = parser.parse_args()
    content = render_csv()
    if args.check:
        if not OUTPUT.is_file() or OUTPUT.read_text(encoding="utf-8") != content:
            raise SystemExit("data/strength.csv is missing or out of date")
        print("data/strength.csv matches manual.typ")
    else:
        OUTPUT.write_bytes(content.encode("utf-8"))
        print("Updated data/strength.csv")


if __name__ == "__main__":
    main()
