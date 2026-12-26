# Contributing to `pokax`

All repositories in the [`pokax`](https://github.com/pokax) organization follow the unified engineering standards defined in [`pokax/.github/STANDARDS.md`](https://github.com/pokax/.github/blob/main/STANDARDS.md).

## Quick Setup

```bash
# Enable org-standard Husky + Commitlint Git hooks (requires Node.js >= 20)
npm install
```

## Core Requirements

1. **Conventional Commits**: `<type>(<scope>): <summary>` (header ≤ 100 chars, lowercase type/scope).
2. **Zero-warning lints**:
   - Rust: `cargo fmt --all -- --check` and `cargo clippy --all-targets -- -D warnings`
   - Python: `ruff check .`
3. **Tests & Honesty Gate**: All unit/integration tests must pass; never weaken differential oracle checks or silently skip unsupported mechanics.
4. **Standards Drift**: Do not hand-edit org-managed config files (`.editorconfig`, `rustfmt.toml`, `commitlint.config.mjs`, `LICENSE`, `.husky/commit-msg`); propose changes in [`pokax/.github`](https://github.com/pokax/.github) first and sync downstream.
