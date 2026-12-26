# `pokax/.github`

[![CI](https://github.com/pokax/.github/actions/workflows/ci.yml/badge.svg)](https://github.com/pokax/.github/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Single source of truth for **`pokax` organization** engineering standards, canonical configuration files, GitHub community health defaults, and reusable GitHub Actions CI workflows.

## What This Repository Provides

| Path | Mechanism | Scope |
|---|---|---|
| [`profile/README.md`](profile/README.md) | GitHub Org Profile | Rendered at [`github.com/pokax`](https://github.com/pokax) |
| [`STANDARDS.md`](STANDARDS.md) | Engineering specification | Authoritative org rules for Git, Rust, Python, Hooks, CI, and Testing |
| [`CONTRIBUTING.md`](CONTRIBUTING.md), [`SECURITY.md`](SECURITY.md), [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md) | Auto-inherited community health files | Applied automatically to all `pokax/*` repos without local overrides |
| [`.github/PULL_REQUEST_TEMPLATE.md`](.github/PULL_REQUEST_TEMPLATE.md), [`.github/ISSUE_TEMPLATE/`](.github/ISSUE_TEMPLATE/) | Auto-inherited PR & Issue templates | Shown automatically in every `pokax/*` repository |
| [`.github/workflows/reusable-*.yml`](.github/workflows/) | Reusable `workflow_call` CI | Called directly by `pokax/*` repos (`uses: pokax/.github/.github/workflows/...@main`) |
| [`workflow-templates/`](workflow-templates/) | GitHub Actions workflow templates | Surfaced under **Actions → New workflow** in every `pokax/*` repo |
| [`configs/`](configs/) + [`scripts/sync-standards.sh`](scripts/sync-standards.sh) | Canonical shared configs & drift checker | Synced into repos and verified automatically in CI via `reusable-standards-check.yml` |

## Syncing or Checking a Repository Against Org Standards

```bash
# Sync canonical files (.editorconfig, rustfmt.toml, commitlint.config.mjs, LICENSE, .husky/commit-msg)
./scripts/sync-standards.sh /path/to/pokax-repo

# Check for configuration drift (exits non-zero on mismatch; used by org CI)
./scripts/sync-standards.sh --check /path/to/pokax-repo
```

## Reusable Workflows

| Workflow | Purpose |
|---|---|
| `pokax/.github/.github/workflows/reusable-rust.yml@main` | `cargo fmt --check`, `cargo clippy -- -D warnings`, optional extra clippy pass, `cargo test`, optional doc-tests & `cargo doc -D warnings` |
| `pokax/.github/.github/workflows/reusable-python-lint.yml@main` | `ruff check` (and optional `ruff format --check`) |
| `pokax/.github/.github/workflows/reusable-commitlint.yml@main` | PR Conventional Commits validation against canonical `configs/commitlint.config.mjs` |
| `pokax/.github/.github/workflows/reusable-standards-check.yml@main` | Verifies repo configs match `pokax/.github/configs/` with zero drift |

See [`STANDARDS.md`](STANDARDS.md) for the complete specification and new-repository onboarding checklist.
