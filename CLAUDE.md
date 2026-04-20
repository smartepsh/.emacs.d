# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository overview

This is the user's personal Emacs configuration (`~/.emacs.d`). Configuration is written in **Org-mode** files and loaded via `org-babel-load-file` — editing `.el` files directly in `configs/` or `helpers/` is usually wrong, because they are tangled/loaded from the corresponding `.org` files.

Entry flow:
- `early-init.el` runs first (Emacs 27+ convention): disables `package-enable-at-startup`, sets startup GC threshold, native-comp tuning, and suppresses UI chrome via `default-frame-alist` to avoid flashing.
- `init.el` bootstraps `straight.el`, fetches a newer org (from `bzg/org-mode` `bugfix` branch) via `use-package` so the built-in 9.7 doesn't win, then `org-babel-load-file`s `config.org`.
- `config.org` is the main config. Near the end it calls `org-babel-load-file` on `configs/base.org` (knowledge base / org-roam / icloud paths) and `configs/prog.org` (LSP, language modes).
- `helpers/helpers.org` is tangled (not babel-loaded) by `config.org`; `helpers/` is also added to `load-path`.

So the correct edit target is almost always an `.org` file. After editing, reload by restarting the Emacs daemon or re-evaluating the relevant block; there is no build/test command for this repo.

## Key conventions in this config

- **Package management**: `straight.el` (bootstrapped in `init.el`) combined with built-in `use-package`. `package.el` is disabled (`package-enable-at-startup nil` in `early-init.el`); there is no ELPA fallback. `straight-use-package-by-default` is `t`, so every `use-package` form implicitly becomes a straight recipe — declare built-ins (e.g. `eglot`, `dired`, `tramp`, `tab-bar`) with `:straight nil`. GitHub sources use `:straight (name :type git :host github :repo "user/repo" ...)`. Version lockfile at `straight/versions/default.el` — regenerate with `M-x straight-freeze-versions`.
- **Custom file**: `custom.el` is loaded if present; don't hand-edit unless intentional — Emacs rewrites it.
- **Server mode**: Emacs is run as a daemon (socket name `kenton`); frames are opened via `emacsclient --socket-name=kenton -c`. `s-q` is rebound to `delete-frame` so it does not kill the server.
- **Leader keys** (via `general.el` + `evil`): `SPC` is the common leader (`common-leader`), `,` is the local/mode leader (`local-leader`). When adding keybindings, prefer these definers over raw `global-set-key`.
- **Private namespace**: helper functions/vars are prefixed `private/` (e.g. `private/config-directory`, `private/open-eat`). Match this when adding helpers.
- **Paths**: `base-directory` resolves to iCloud (`~/Library/Mobile Documents/com~apple~CloudDocs/KentonBase/`). `org-directory`, `document-directory`, `agenda-file` are derived from it in `configs/base.org`. Don't hardcode absolute iCloud paths in new code — reuse these vars.
- **Platform**: macOS-only assumptions throughout (`ns-command-modifier`, `gls` for dired, `/opt/homebrew` for librime, `sysctl hw.model` for window split heuristic). Don't add Linux/Windows branches unless asked.

## External dependencies the config assumes

Installed via Homebrew (referenced in config comments):
- `uv` (Python env at `.venv/` under config dir — used as `python-shell-interpreter`)
- `hunspell` (flyspell), `librime` (rime input method), `emacs-lsp-booster`
- `fd poppler ffmpegthumbnailer mediainfo vips 7zip imagemagick` (dirvish previews)
- `gls` (coreutils, for dired)
- `rclone` (webdav sync in `base.org`)
- Language servers: `expert_darwin_arm64` (Elixir, configured in `prog.org`)

## Gotchas

- `straight/` directory is gitignored but must exist at runtime — it's bootstrapped on first launch. The checked-in `straight/versions/default.el` lockfile pins every package's commit across machines.
- Newer org is fetched via straight in `init.el` *before* `config.org` loads, so that the built-in 9.7 doesn't get locked in by any earlier `(require 'org)`. The `(use-package org ...)` block in `configs/base.org` only handles configuration.
- Many blocks use `:tangle no` (eval-only, treated as documentation) or `:tangle no` guarding disabled experiments. Preserve `:tangle` headers when editing.
- `before-save-hook` strips trailing whitespace from all file-backed buffers (except pdf/image modes). Expect diffs on save — and be aware this can accidentally dirty files under `straight/repos/` if you open and save a package source by mistake.
