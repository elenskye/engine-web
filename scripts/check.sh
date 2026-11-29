#!/bin/sh
set -eu

cd "$(dirname "$0")/.."
# 测试不碰所有 App 共用的花钱账本（engine-core spend）
ENGINE_LEDGER_DIR=$(mktemp -d "${TMPDIR:-/tmp}/engine-ledger-check.XXXXXX")
export ENGINE_LEDGER_DIR
trap 'rm -rf "$ENGINE_LEDGER_DIR"' EXIT
cargo fmt --check
cargo test
cargo test --features fake
# 渲染（v0.5）：Mac 上真开 WebKit（本机起夹具，不联网）
cargo test --features fake,render
cargo clippy --all-targets -- -D warnings
cargo clippy --all-targets --features fake -- -D warnings
cargo clippy --all-targets --features fake,render -- -D warnings
