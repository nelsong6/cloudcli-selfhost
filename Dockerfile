# Self-hosted CloudCLI (siteboon/claudecodeui).
FROM node:22-alpine

ARG CLOUDCLI_VERSION=1.31.5
ARG CLAUDE_CODE_VERSION=latest

# Build deps for node-pty (cloudcli postinstall) + runtime utilities
# cloudcli expects on PATH (git is used by the source-control surface).
RUN apk add --no-cache \
        bash \
        ca-certificates \
        curl \
        git \
        g++ \
        make \
        python3

# Claude Code CLI — what cloudcli's backend spawns to drive the agent.
RUN npm install -g "@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}"

# CloudCLI itself.
RUN npm install -g "@cloudcli-ai/cloudcli@${CLOUDCLI_VERSION}"

# Run as the prebaked node user (uid/gid 1000). Required by claude's
# bypassPermissions safety check (refuses uid 0).
USER node
WORKDIR /home/node

ENV HOST=0.0.0.0
ENV SERVER_PORT=3001
ENV DATABASE_PATH=/home/node/.cloudcli/auth.db

EXPOSE 3001

# Default command. The Deployment overrides this with a wrapper that
# symlinks the Claude credentials Secret into ~/.claude/ before exec.
CMD ["cloudcli"]
