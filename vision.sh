#!/bin/bash
# vision.sh <image.png> [prompt]
# Calls Mimo v2.5 via Crush's opencode-go provider and prints the JSON response.

set -e
IMAGE="${1:?usage: vision.sh <image.png> [prompt]}"
PROMPT="${2:-Eres un evaluador. Debes responder ÚNICAMENTE con JSON, sin razonamiento, sin explicación, sin markdown. {\"visible\": bool, \"color\": string, \"time\": string}}"
API_KEY="${OPENCODE_GO_API_KEY:?OPENCODE_GO_API_KEY not set}"
API_URL="https://opencode.ai/zen/go/v1/chat/completions"
DIR="$(cd "$(dirname "$0")" && pwd)"

B64=$(base64 -w0 "$IMAGE")

# Escape prompt as JSON string
ESCAPED_PROMPT=$(python3.12 -c "import json,sys; print(json.dumps(sys.argv[1]))" "$PROMPT")

curl -s "$API_URL" \
  -H "Authorization: Bearer $API_KEY" \
  -H "Content-Type: application/json" \
  -d "{
    \"model\": \"mimo-v2.5\",
    \"messages\": [{
      \"role\": \"user\",
      \"content\": [
        {\"type\": \"text\", \"text\": $ESCAPED_PROMPT},
        {\"type\": \"image_url\", \"image_url\": {\"url\": \"data:image/png;base64,$B64\"}}
      ]
    }],
    \"max_tokens\": 2048
  }" | python3.12 "$DIR/vision_parse.py"
