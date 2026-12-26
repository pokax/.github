## Summary

<!-- Briefly describe what changed and why. -->

## Verification

- [ ] `cargo fmt --all -- --check` & `cargo clippy --all-targets -- -D warnings` (if Rust changed)
- [ ] `ruff check .` & `pytest` (if Python changed)
- [ ] Differential parity / viewer-isolation / protocol roundtrip tests pass without weakening checks
- [ ] Commit messages follow [Conventional Commits](https://github.com/pokax/.github/blob/main/STANDARDS.md#2-git-workflow--commit-convention)

## Breaking / Protocol Impact

<!-- Note any PkAI schema, observation shape, action mask, or submodule changes, or write "None". -->
