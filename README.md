# dustty

Personal Emacs configuration — minimal, AI-native, terminal-first.

Built on [Nano Emacs](https://github.com/rougier/nano-emacs) (Nord dark theme) with god-mode, vertico, and a unified AI hub centered on gptel.

## Stack

```
AI Hub        gptel (Claude + Ollama) + org-ai + aider + opencode CLI
Org           org-mode, org-roam, org-modern, plantuml
Dev           eglot (LSP), magit, vterm
Completion    vertico + orderless + marginalia + consult + cape
Editing       god-mode (Esc = Ctrl lock) + which-key
Style         nano-emacs (Nord dark, header-line modeline)
Package       straight.el + use-package
```

## Requirements

- GNU Emacs 29+
- Fira Code and Roboto Mono fonts
- Optional: [Ratty](https://github.com/orhun/ratty) GPU terminal emulator
- Optional: plantuml.jar for diagram rendering

## Quick Start

```bash
# Clone into ~/.emacs.d
git clone https://github.com/alhaymoni94/dustty.git ~/.emacs.d

# Install fonts (macOS)
brew install font-fira-code font-roboto-mono

# Install fonts (Linux)
# Copy the .ttf files to ~/.local/share/fonts/ and run fc-cache -fv

# Start Emacs daemon (first run installs all packages via straight.el)
emacs --daemon
emacsclient -nw

# Optional: ratty GPU terminal
cargo install ratty
cp ratty.toml ~/.config/ratty/
```

## Keybindings

| Prefix | Purpose |
|---|---|
| `Esc` | god-mode (modifier lock — Esc x f = C-x C-f) |
| `C-c a` | org-agenda |
| `C-c c` | org-capture |
| `C-c n` | org-roam (f=find, i=insert, t=tag) |
| `C-c ;` | **AI hub** — `;;` chat, `;s` send, `;x` opencode, `;p` aider |
| `C-c e` | eglot/LSP (f=format, r=rename, a=actions) |
| `C-c p` | completion at point |
| `C-x b` | consult-buffer |
| `C-x g` | magit |
| `C-x C-r` | consult-recent-file |

## AI Setup

### Claude (Anthropic)
```bash
export ANTHROPIC_API_KEY="sk-ant-..."
```

### Ollama (local)
```bash
ollama pull llama3.2:latest
ollama pull codellama:latest
```

Switch backends in gptel with `M-x gptel` then choose the backend.

### opencode CLI
```bash
# Install opencode
npm i -g @anthropic-ai/opencode   # or your package manager
```

Interact via `C-c ; x` (ask) or `C-c ; r` (review region).

## Documentation

See [`doc/index.org`](doc/index.org) for:

- [Setup Guide](doc/setup.org) — installation, fonts, API keys
- [Keybindings Reference](doc/keybindings.org) — complete keybinding tree, god-mode mappings
- [AI Hub](doc/ai-hub.org) — gptel, org-ai, aider, opencode workflows
- [Architecture & Decisions](doc/architecture.org) — design rationale, rejected alternatives, deferred features
- [FAQ](doc/faq.org) — common issues, troubleshooting

## Structure

```
~/.emacs.d/
├── init.el          # Full configuration
├── ratty.toml       # Ratty GPU terminal config
├── .gitignore
├── README.md
└── doc/             # Full documentation (org-mode)
    ├── index.org
    ├── setup.org
    ├── keybindings.org
    ├── ai-hub.org
    ├── architecture.org
    └── faq.org
```

## Architecture

```
┌──────────────────────────────────────┐
│         Emacs daemon + -nw           │
│  ┌──────────┬──────────┬──────────┐  │
│  │ Org      │ Code     │ AI Chat  │  │
│  │ agenda   │ + LSP    │ gptel    │  │
│  │ roam     │ + magit  │ org-ai   │  │
│  │ plantuml │ + vterm  │ opencode │  │
│  └──────────┴──────────┴──────────┘  │
│   nano-emacs styling + header-line   │
└──────────────────────────────────────┘
```

## License

MIT
