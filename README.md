# cloudcli-selfhost

Self-hosted standalone deployment of [siteboon/claudecodeui][upstream] (CloudCLI) on Claude subscription auth. Single-user, single-replica.

[upstream]: https://github.com/siteboon/claudecodeui

## URL

https://cloudcli.glimmung.dev.romaine.life

## State

- `~/.cloudcli/auth.db` — cloudcli's SQLite (lone user, JWT secret, project metadata).
- `~/.claude/projects/` — Claude Code session JSONL transcripts.
- `~/.claude/.credentials.json` — symlink to `/var/secrets/claude/credentials.json`, materialized from the `claude-code-credentials` ExternalSecret.

A single `ReadWriteOnce` PVC at `/home/node` carries the first two. The Secret mount is the live OAuth blob refreshed by `claude-credentials-refresher` (in `tank-operator`); the symlink is so subprocess reads pick up rotation without subPath staleness.

## Auth posture

- **CloudCLI account**: cloudcli's own bcrypt+JWT. The first browser visit shows a one-time registration screen; cloudcli locks to single-user thereafter.
- **Claude provider**: subscription via OAuth tokens at `~/.claude/.credentials.json`. `ANTHROPIC_API_KEY` is intentionally **not** set so cloudcli can't fall back to API-key billing.

## Build / rollout

Push to `main` triggers `.github/workflows/build-and-rollout.yml`:

1. Build `ghcr.io/nelsong6/cloudcli-selfhost:build-<RUN>-<ATTEMPT>` (and `:latest`).
2. `scripts/update-image.sh` rewrites the image tag in `k8s/server.yaml`.
3. Workflow commits the manifest back to `main`. ArgoCD reconciles and rolls.
