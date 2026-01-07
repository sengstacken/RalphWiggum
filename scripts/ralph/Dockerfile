# Use Node 20 (Bookworm) for broad compatibility
FROM node:20-bookworm-slim

# Install system dependencies
# - git: Required for version control
# - procps: Process monitoring
# - build-essential: Compiling native addons
# - curl/wget: Utilities
RUN apt-get update && apt-get install -y \
    git \
    procps \
    build-essential \
    curl \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Install Claude Code globally
RUN npm install -g @anthropic-ai/claude-code

# Install Google Gemini CLI globally
RUN npm install -g @google/gemini-cli

# Set working directory
WORKDIR /app

# Configure Git to trust the workspace (fixes "unsafe repository" errors)
RUN git config --global --add safe.directory /app

# Set default command
CMD ["claude", "--help"]
