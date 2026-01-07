#!/bin/bash
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
IMAGE_NAME="ralph-runner"
CONFIG_FILE="$SCRIPT_DIR/config.json"

# Colors
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${CYAN}🧠 Starting Ralph Planning Session...${NC}"

# Read Config
if [ ! -f "$CONFIG_FILE" ]; then
    echo -e "${RED}Error: config.json not found.${NC}"
    exit 1
fi

AGENT_PROVIDER=$(grep -o '"agentProvider": *"[^"]*"' "$CONFIG_FILE" | cut -d'"' -f4)
echo "Using Agent: $AGENT_PROVIDER"

# Build Image
docker build -t "$IMAGE_NAME" "$SCRIPT_DIR" > /dev/null

# Auth & Command Setup
AUTH_OPTS=""
CMD=""

if [ "$AGENT_PROVIDER" == "claude" ]; then
    # Claude Setup
    if [ -n "$ANTHROPIC_API_KEY" ]; then
        AUTH_OPTS="-e ANTHROPIC_API_KEY=$ANTHROPIC_API_KEY"
    elif [ -f "$HOME/.claude.json" ]; then
        AUTH_OPTS="-v $HOME/.claude.json:/root/.claude.json"
    fi
    
    CMD=("claude" "--system-prompt" "You are a Technical Product Manager. Guide the user through the PRD and Task generation process." "--prompt" "Ready to plan. Please read 'scripts/ralph/planning/1-create-prd.md' and ask me what I want to build.")

elif [ "$AGENT_PROVIDER" == "gemini" ]; then
    # Gemini Setup
    if [ -n "$GEMINI_API_KEY" ]; then
        AUTH_OPTS="-e GEMINI_API_KEY=$GEMINI_API_KEY"
    elif [ -n "$GOOGLE_API_KEY" ]; then
         AUTH_OPTS="-e GOOGLE_API_KEY=$GOOGLE_API_KEY"
    fi
    
    # Pass Google Cloud credentials if available
    if [ -n "$GOOGLE_APPLICATION_CREDENTIALS" ]; then
        AUTH_OPTS="$AUTH_OPTS -e GOOGLE_APPLICATION_CREDENTIALS=/app/gcp_creds.json -v $GOOGLE_APPLICATION_CREDENTIALS:/app/gcp_creds.json"
    fi

    # Gemini Command (Note: Adjust flags if Gemini CLI syntax differs for system prompt)
    # Assuming interactive mode is desired. We prepend the system instructions to the first prompt.
    CMD=("gemini" "chat" "--system" "You are a Technical Product Manager. Guide the user through the PRD and Task generation process." "--message" "Ready to plan. Please read 'scripts/ralph/planning/1-create-prd.md' and ask me what I want to build.")

else
    echo -e "${RED}Unknown provider: $AGENT_PROVIDER${NC}"
    exit 1
fi

echo "-------------------------------------"
echo "Step 1: Tell the agent your feature idea (using prompt 1-create-prd.md)"
echo "Step 2: Answer clarifying questions."
echo "Step 3: Ask to generate tasks (using prompt 2-create-tasks.md)"
echo "Step 4: Ask to SAVE output to 'scripts/ralph/prd.json' (using prompt 3-json-converter.md)"
echo "-------------------------------------"

# Interactive Docker Run
docker run --rm -it \
    -v "$PROJECT_ROOT":/app \
    $AUTH_OPTS \
    "$IMAGE_NAME" \
    "${CMD[@]}"