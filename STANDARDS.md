# `pokax` Organization Engineering Standards

This document is the authoritative engineering standard shared across all repositories in the [`pokax`](https://github.com/pokax) GitHub organization.

---

## 1. Repository Architecture & Hygiene

- **License**: All public repositories use the **MIT License** ([`configs/LICENSE`](configs/LICENSE)).
- **Default branch**: `main`.
- **Layering boundaries**:
  - Protocol crates (e.g. `pokax/pkai`) must remain dependency-minimal and completely decoupled from battle simulators, species/move dexes, and ML/Python bindings.
  - Simulator / RL repositories (e.g. `pokax/pokax`) consume shared crates via Git submodules or versioned crate dependencies rather than duplicating schema code.
- **MSRV honesty**: Every Rust `Cargo.toml` must declare an accurate `rust-version` that is compatible with all locked dependencies and enforced by Clippy's `incompatible_msrv` lint.
- **Package purity**: Publishable Rust crates must set `exclude` in `Cargo.toml` so development tooling (`package.json`, `package-lock.json`, `.husky`, `.github`, `commitlint.config.mjs`, `.editorconfig`) never leaks into `cargo package --list`.
- **No committed artifacts**: Never commit build outputs (`target/`, `node_modules/`, `.venv/`, `__pycache__/`, `*.whl`, `*.pkai.jsonl.zst` scratch dumps).

---

## 2. Git Workflow & Commit Convention

All commits across every `pokax/*` repository must follow [Conventional Commits](https://www.conventionalcommits.org/):

```text
<type>(<optional-scope>): <short imperative summary>
```

| Rule | Value |
|---|---|
| Allowed `type` | `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert` |
| `type` / `scope` case | `lower-case` |
| Header max length | `100` characters |
| Empty subject | Forbidden |

Enforced locally by Husky (`commit-msg`) + [`configs/commitlint.config.mjs`](configs/commitlint.config.mjs), and unconditionally on every Pull Request by `reusable-commitlint.yml`.

### Submodule Updates

- Protocol or shared-crate changes land in the upstream repository first (with passing CI), then the consumer repo updates its submodule pointer in a focused commit (e.g. `chore(submodule): bump crates/pkai to <sha>`).

---

## 3. Language Toolchains & Quality Gates

### Formatting (All Languages)

- Every repository includes canonical [`.editorconfig`](configs/.editorconfig): UTF-8, LF line endings, final newline, trim trailing whitespace, 4 spaces default, 2 spaces for `json/yml/yaml/toml/md/js/mjs/ts/sh`, tabs for `Makefile`.

### Rust

- Formatter: canonical [`rustfmt.toml`](configs/rustfmt.toml) (`edition = "2021"`, `max_width = 100`, `newline_style = "Unix"`, `use_field_init_shorthand = true`, `use_try_shorthand = true`).
- Mandatory checks:
  ```bash
  cargo fmt --all -- --check
  cargo clippy --all-targets -- -D warnings
  cargo test
  ```
- Optional / crate-specific checks:
  - Feature-gated modules (e.g. PyO3 `--features python`): must also pass `cargo clippy --features <feat> --lib -- -D warnings`.
  - Standalone library crates (e.g. `pkai`): must pass `cargo test --doc` and `RUSTDOCFLAGS="-D warnings" cargo doc --no-deps`.

### Python

- Supported runtime: Python ≥ 3.11 (Ruff target `py312`).
- Linter: `ruff` using canonical baseline ([`configs/ruff.toml`](configs/ruff.toml): `line-length = 120`, `select = ["E", "F", "I", "W"]`, `ignore = ["E501"]`), declared in `pyproject.toml` or `ruff.toml`.
- Mandatory checks:
  ```bash
  ruff check .
  pytest -v
  ```

### Node.js (Dev Tooling / Reference Simulators)

- Minimum runtime: Node.js ≥ 20.
- Commit `package-lock.json` whenever `package.json` is present so CI uses deterministic `npm ci`.

---

## 4. Local Git Hooks (Husky + Commitlint) & Org CI

### Local Hooks

Every repository uses Husky v9 + `@commitlint/cli` v19 so contributors have a uniform local workflow across Rust, Python, and Node repositories:

| Hook | Standard Command | Purpose |
|---|---|---|
| `pre-commit` | `cargo fmt --all -- --check`, `cargo clippy --all-targets -- -D warnings` (+ `ruff check .` for Python repos) | Block unformatted or lint-failing commits |
| `commit-msg` | `npx --no -- commitlint --edit "$1"` | Enforce Conventional Commits |
| `pre-push` | Fast unit tests (`cargo test`, plus doc tests/docs for standalone crates) | Catch regressions before pushing |

> **Trade-off note for pure-Rust crates**: Enabling local Husky hooks requires Node.js (≥ 20) and a one-time `npm install`. Pure-Rust building, testing, and `cargo package` never depend on Node.js; if a contributor skips `npm install`, GitHub Actions CI still enforces every gate unconditionally.

### Reusable GitHub Actions CI

Repositories must **call the shared workflows** in `pokax/.github` instead of duplicating CI steps:

- `pokax/.github/.github/workflows/reusable-rust.yml@main`
- `pokax/.github/.github/workflows/reusable-python-lint.yml@main`
- `pokax/.github/.github/workflows/reusable-commitlint.yml@main`
- `pokax/.github/.github/workflows/reusable-standards-check.yml@main`

The `reusable-standards-check.yml` workflow verifies on every push and PR that canonical files (`.editorconfig`, `rustfmt.toml`, `commitlint.config.mjs`, `LICENSE`, `.husky/commit-msg`) match `pokax/.github/configs/` with zero drift.

---

## 5. Verification & Truthfulness Gate

- **No silent skips**: Never weaken differential oracle assertions (e.g. Pokémon Showdown parity checks) or suppress unsupported mechanics to make tests pass.
- **Explicit capability reporting**: Unsupported game entities must be marked explicitly (e.g. `SupportStatus::Unsupported`) and reported accurately.
- **Deterministic reproduction**: Parity, fuzz, and protocol tests must log exact seeds and pinned upstream commit hashes when failing.
- **Viewer isolation**: Any change touching battle events or observation encoding must preserve zero hidden-information leakage under Closed Team Sheets (CTS).

---

## 6. New Repository Onboarding Checklist

1. Create the repository under `pokax/` with MIT license and default branch `main`.
2. Run the org sync script from a local checkout of `pokax/.github`:
   ```bash
   /path/to/pokax-.github/scripts/sync-standards.sh /path/to/new-repo
   ```
3. Add `package.json` with `husky` + `@commitlint/cli` + `@commitlint/config-conventional`, configure `.husky/pre-commit` and `.husky/pre-push`, and run `npm install`.
4. Add `.github/workflows/ci.yml` from **Actions → New workflow** (`pokax` org workflow templates) calling `pokax/.github`'s reusable workflows (including `reusable-standards-check.yml`).
5. Add a high-signal `README.md` (problem statement, architecture/scope, runnable quickstart, quality commands) and a concise repo-specific `CONTRIBUTING.md` linking back to this document.
6. Set the repository's GitHub description and topics.
