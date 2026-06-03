#!/usr/bin/env python3.12
"""Parse Mimo API response, extract JSON from content or reasoning_content."""
import re
import json
import sys

raw = sys.stdin.read()
if not raw.strip():
    print("ERROR: empty response", file=sys.stderr)
    sys.exit(1)

try:
    resp = json.loads(raw)
except json.JSONDecodeError as e:
    print(f"ERROR: invalid JSON: {e}", file=sys.stderr)
    sys.exit(1)

choices = resp.get('choices', [])
if not choices:
    print(f"ERROR: no choices: {json.dumps(resp)[:300]}", file=sys.stderr)
    sys.exit(1)

msg = choices[0].get('message', {})
content = msg.get('content')
reasoning = msg.get('reasoning_content')

# Try content first, then reasoning_content
text = content or reasoning

if not text:
    print(f"ERROR: no content or reasoning: {json.dumps(msg)[:300]}", file=sys.stderr)
    sys.exit(1)

# If it's reasoning_content, try to find a JSON block in it
if not content and reasoning:
    # Look for JSON starting with { after the reasoning
    json_match = re.search(r'\{\s*"[^"]+"\s*:', reasoning)
    if json_match:
        # Extract from the JSON start to the end of the string
        candidate = reasoning[json_match.start():]
        # Find the matching closing brace
        depth = 0
        end = 0
        for i, ch in enumerate(candidate):
            if ch == '{': depth += 1
            elif ch == '}': depth -= 1
            if depth == 0:
                end = i + 1
                break
        if end > 0:
            text = candidate[:end]

# Strip markdown fences
text = re.sub(r'^```\w*\n?', '', text)
text = re.sub(r'\n?```$', '', text)
print(text.strip())
