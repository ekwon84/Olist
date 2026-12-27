"""Check a run's log: did the agent see the skill, or read outside its folder?

Usage: python audit_run.py LOG.jsonl RUN_FOLDER
"""
import json
import re
import sys

log, folder = sys.argv[1:]
text = open(log).read()
calls, outside, tokens = [], [], 0

for line in text.splitlines():
    try:
        message = json.loads(line).get("message") or {}
    except json.JSONDecodeError:
        continue
    if not isinstance(message, dict) or not isinstance(message.get("content"), list):
        continue
    for part in message["content"]:
        if part.get("type") != "tool_use":
            continue
        given = part["input"]
        calls.append(part["name"])
        # Only paths and commands matter here, not the text of files the agent writes.
        target = given.get("file_path") or given.get("command") or ""
        for path in re.findall(r"(?<![\w.])/(?:tmp|home|root|etc)[\w./-]*", target):
            if not path.startswith(folder):
                outside.append(path)
        if re.search(r"(^|[\s/])\.\.(/|\s|$)", target):
            outside.append("uses '..': " + target[:100])

print("tool calls:", {name: calls.count(name) for name in sorted(set(calls))})
print("skill name in log:", text.count("exploratory-sales-analysis"))
print("skill text in log:", text.count("Split price from mix"))
print("SKILL.md in log:", text.count("SKILL.md"))
print("answer key in log:", text.count("ANSWER_KEY") + text.count("answer_key"))
print("paths outside the folder:", sorted(set(outside)) or "none")
