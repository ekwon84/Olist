"""Copy run outputs for judging under random labels, with mentions of the skill removed.

Usage: python blind_runs.py OUTPUT_FOLDER MAP.csv RUN_FOLDER [RUN_FOLDER ...]
"""
# Mentions are deleted without a marker, because a marker would show which runs had the skill.
import csv
import pathlib
import random
import re
import sys

out, map_file, *runs = sys.argv[1:]
hide = re.compile(r"exploratory[- ]sales[- ]analysis|SKILL\.md|\bskill\b", re.I)
random.SystemRandom().shuffle(runs)

with open(map_file, "w", newline="") as handle:
    writer = csv.writer(handle)
    for number, run in enumerate(runs, 1):
        label = f"run_{number:02d}"
        folder = pathlib.Path(out, label)
        folder.mkdir(parents=True)
        for path in sorted(pathlib.Path(run).iterdir()):
            if path.name == "brief.md" or path.suffix == ".sql":
                text = path.read_text().replace(run, "FOLDER")
                (folder / path.name).write_text(hide.sub("", text))
        writer.writerow([label, run])
