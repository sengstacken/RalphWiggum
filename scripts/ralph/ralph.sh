#!/bin/bash
set -e

# Configuration
MAX_ITERATIONS=${1:-15}
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
IMAGE_NAME="ralph-runner"
CONFIG_FILE="$SCRIPT_DIR/config.json"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}🚀 Initializing Ralph Execution Loop...${NC}"

# Read Config
if [ ! -f "$CONFIG_FILE" ]; then
    echo -e "${RED}Error: config.json not found.${NC}"
    exit 1
fi

AGENT_PROVIDER=$(grep -o '"agentProvider": *"[^"]*"' "$CONFIG_FILE" | cut -d'"' -f4)
echo "Using Agent: $AGENT_PROVIDER"

# 1. Build Image
docker build -t "$IMAGE_NAME" "$SCRIPT_DIR" > /dev/null

# 2. Auth & Command Setup
AUTH_OPTS=""
CMD_PREFIX=""
CMD_SUFFIX=""

if [ "$AGENT_PROVIDER" == "claude" ]; then
    # Claude Auth
    if [ -n "$ANTHROPIC_API_KEY" ]; then
        AUTH_OPTS="-e ANTHROPIC_API_KEY=$ANTHROPIC_API_KEY"
    elif [ -f "$HOME/.claude.json" ]; then
        AUTH_OPTS="-v $HOME/.claude.json:/root/.claude.json"
    else
        echo -e "${RED}❌ Error: No Claude credentials found.${NC}"
        exit 1
    fi
    CMD_PREFIX="claude -p"
    CMD_SUFFIX="--dangerously-skip-permissions"

elif [ "$AGENT_PROVIDER" == "gemini" ]; then
    # Gemini Auth
    if [ -n "$GEMINI_API_KEY" ]; then
        AUTH_OPTS="-e GEMINI_API_KEY=$GEMINI_API_KEY"
    elif [ -n "$GOOGLE_API_KEY" ]; then
         AUTH_OPTS="-e GOOGLE_API_KEY=$GOOGLE_API_KEY"
    fi
    
    if [ -n "$GOOGLE_APPLICATION_CREDENTIALS" ]; then
        AUTH_OPTS="$AUTH_OPTS -e GOOGLE_APPLICATION_CREDENTIALS=/app/gcp_creds.json -v $GOOGLE_APPLICATION_CREDENTIALS:/app/gcp_creds.json"
    fi
    
    # Check if we have any auth
    if [ -z "$AUTH_OPTS" ]; then
         echo -e "${RED}❌ Error: No Gemini credentials found (GEMINI_API_KEY, GOOGLE_API_KEY, or GOOGLE_APPLICATION_CREDENTIALS).${NC}"
         exit 1
    fi

    CMD_PREFIX="gemini --prompt"
    CMD_SUFFIX=""
else
    echo -e "${RED}Unknown provider: $AGENT_PROVIDER${NC}"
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
  
  # Run Dockerized Agent
  docker run --rm \
    -v "$PROJECT_ROOT":/app \
    $AUTH_OPTS \
    -e GIT_AUTHOR_NAME="Ralph Agent" \
    -e GIT_AUTHOR_EMAIL="ralph@machine.ai" \
    -e GIT_COMMITTER_NAME="Ralph Agent" \
    -e GIT_COMMITTER_EMAIL="ralph@machine.ai" \
    "$IMAGE_NAME" \
    $CMD_PREFIX "$PROMPT_CONTENT" $CMD_SUFFIX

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