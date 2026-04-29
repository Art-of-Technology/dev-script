# dev-script

Mac developer environment bootstrap.

## Run

```bash
cd ~/projects/dev-script
chmod +x install-dev-tools.sh
./install-dev-tools.sh              # install everything
./install-dev-tools.sh --dry-run    # preview only
./install-dev-tools.sh core         # CLI tools only
./install-dev-tools.sh languages    # node/bun/python/go/rust/deno
./install-dev-tools.sh apps         # GUI apps (vscode, cursor, etc.)
```

The script is idempotent — re-running skips anything already installed.

## What's inside

- **Prereqs**: Xcode Command Line Tools, Homebrew
- **Core CLI**: git, gh, jq, yq, ripgrep, fd, fzf, bat, eza, tmux, starship, direnv, docker, docker-compose, …
- **Languages**: node, npm, bun, pnpm, yarn, fnm, python, pyenv, pipx, uv, go, rust, deno
- **Apps**: VS Code, Cursor, iTerm2, Ghostty, Rectangle, Raycast, Chrome, Firefox, Slack, Notion, Postman, TablePlus, OrbStack, Figma, Spotify, VLC, fonts

Edit `install-dev-tools.sh` to add or remove packages — the lists are plain arrays.
