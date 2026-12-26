# pokax

High-precision Pokémon battle simulation, canonical reinforcement learning protocols, and JAX-ready training environments.

## Repositories

| Repository | Role | Tech Stack |
|---|---|---|
| [`pokax/pokax`](https://github.com/pokax/pokax) | Exact Pokémon Champions battle simulator (`Singles 6-choose-3` Reg M-D), Rayon vectorized JAX envs, and live local Pokémon Showdown WebSocket bridge | Rust, PyO3, Python, JAX |
| [`pokax/pkai`](https://github.com/pokax/pkai) | **`PkAI v3.0`** ([`crates.io/crates/pkai`](https://crates.io/crates/pkai)) — standalone, strongly-typed, viewer-isolated Pokémon battle wire protocol, O(1) codecs, Showdown adapter, and streaming compressed replay I/O | Pure Rust |
| [`pokax/.github`](https://github.com/pokax/.github) | Organization engineering standards, canonical configs, Husky/Commitlint rules, community health defaults, and reusable GitHub Actions workflows | GitHub Actions, Shell, Node |

## Engineering Principles

1. **Exactness over approximation**: Battle mechanics and PRNG streams are differentially verified against pinned Pokémon Showdown commits — never weaken oracle assertions.
2. **Explicit honesty gates**: Unsupported moves, items, or abilities are tracked explicitly via `SupportStatus`, never silently skipped.
3. **Strict layering & viewer isolation**: Wire protocols (`pkai`) stay completely independent of simulators and ML frameworks; Closed Team Sheets (CTS) isolation is enforced by construction and automated audit.
4. **Unified org toolchain**: Shared `rustfmt`, `clippy -D warnings`, `ruff`, Conventional Commits (Husky + Commitlint), and reusable GitHub Actions CI across every repository. See [`STANDARDS.md`](https://github.com/pokax/.github/blob/main/STANDARDS.md).
