#!/bin/bash
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
IMAGE_NAME="ralph-claude-runner"

# Colors
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}🧠 Starting Ralph Planning Session...${NC}"

# Build Image
docker build -t "$IMAGE_NAME" "$SCRIPT_DIR" > /dev/null

# Auth Setup
AUTH_OPTS=""
if [ -n "$ANTHROPIC_API_KEY" ]; then
    AUTH_OPTS="-e ANTHROPIC_API_KEY=$ANTHROPIC_API_KEY"
elif [ -f "$HOME/.claude.json" ]; then
    AUTH_OPTS="-v $HOME/.claude.json:/root/.claude.json"
fi

echo "-------------------------------------"
echo "Step 1: Tell Claude your feature idea (using prompt 1-create-prd.md)"
echo "Step 2: Answer clarifying questions."
echo "Step 3: Ask to generate tasks (using prompt 2-create-tasks.md)"
echo "Step 4: Ask to SAVE output to 'scripts/ralph/prd.json' (using prompt 3-json-converter.md)"
echo "-------------------------------------"

# Interactive Docker Run
docker run --rm -it \
    -v "$PROJECT_ROOT":/app \
    $AUTH_OPTS \
    "$IMAGE_NAME" \
    claude \
    --system-prompt "You are a Technical Product Manager. Guide the user through the PRD and Task generation process."
    --prompt "Ready to plan. Please read 'scripts/ralph/planning/1-create-prd.md' and ask me what I want to build."
