export REPO_ROOT := justfile_directory()

# Export tool-versions
export RUST_VERSION := `awk '/^rust / {print $2}' .tool-versions`
export CARGO_VERSION := `awk '/^cargo / {print $2}' .tool-versions`
export NODE_VERSION := `awk '/^nodejs / {print $2}' .tool-versions`
export PNPM_VERSION := `awk '/^pnpm / {print $2}' .tool-versions`

mod ui
mod app 'services/crates/app/justfile'
mod gateway 'services/crates/gateway/justfile'

[private]
@default:
  just --list --list-submodules --color always

[group('info')]
@tool-versions:
  echo "Rust: $RUST_VERSION"
  echo "Cargo: $CARGO_VERSION"
  echo "node: $NODE_VERSION"
  echo "pnpm: $PNPM_VERSION"
