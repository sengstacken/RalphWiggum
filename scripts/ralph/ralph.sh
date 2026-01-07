#!/bin/bash
set -e

# Configuration
MAX_ITERATIONS=${1:-15}
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
IMAGE_NAME="ralph-claude-runner"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}🚀 Initializing Ralph Execution Loop...${NC}"

# 1. Build Image
docker build -t "$IMAGE_NAME" "$SCRIPT_DIR" > /dev/null

# 2. Auth Setup
AUTH_OPTS=""
if [ -n "$ANTHROPIC_API_KEY" ]; then
    AUTH_OPTS="-e ANTHROPIC_API_KEY=$ANTHROPIC_API_KEY"
elif [ -f "$HOME/.claude.json" ]; then
    AUTH_OPTS="-v $HOME/.claude.json:/root/.claude.json"
else
    echo -e "${RED}❌ Error: No API Key found.${NC}"
    exit 1
fi

# 3. Check for prd.json
if [ ! -f "$SCRIPT_DIR/prd.json" ]; then
    echo -e "${RED}❌ Error: scripts/ralph/prd.json not found. Run ./plan.sh first.${NC}"
    exit 1
fi

# 4. The Loop
for i in $(seq 1 $MAX_ITERATIONS); do
  echo -e "\n${GREEN}═══ Iteration $i / $MAX_ITERATIONS ═══${NC}"
  
  PROMPT_CONTENT=$(cat "$SCRIPT_DIR/prompt.md")
  
  # Run Dockerized Claude
  # --dangerously-skip-permissions is safe here because we are in a sandbox
  docker run --rm \
    -v "$PROJECT_ROOT":/app \
    $AUTH_OPTS \
    -e GIT_AUTHOR_NAME="Ralph Agent" \
    -e GIT_AUTHOR_EMAIL="ralph@machine.ai" \
    -e GIT_COMMITTER_NAME="Ralph Agent" \
    -e GIT_COMMITTER_EMAIL="ralph@machine.ai" \
    "$IMAGE_NAME" \
    claude -p "$PROMPT_CONTENT" --dangerously-skip-permissions

  # Check completion
  if grep -q '"passes": false' "$SCRIPT_DIR/prd.json"; then
      echo -e "${BLUE}Tasks remaining. Sleeping 5s...${NC}"
      sleep 5
  else
      echo -e "${GREEN}✅ All stories marked as passed!${NC}"
      exit 0
  fi
done

echo -e "${RED}⚠️ Max iterations reached.${NC}"
exit 1
