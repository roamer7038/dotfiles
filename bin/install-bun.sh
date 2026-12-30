#!/bin/bash
#
# bun（JavaScript ランタイム兼ツールキット）を導入する。
# anyenv の管理外なので個別に入れる。~/.bun があれば何もしない。

set -e

if [ -t 1 ]; then
  N=$'\033[0m' G=$'\033[0;32m' Y=$'\033[0;33m' B=$'\033[0;34m' R=$'\033[0;31m'
else N='' G='' Y='' B='' R=''; fi
log_info() { echo "$B[INFO]$N $*"; }
log_ok() { echo "$G[OK]$N $*"; }
log_skip() { echo "$Y[SKIP]$N $*"; }
log_warn() { echo "$Y[WARN]$N $*"; }
log_error() { echo "$R[ERROR]$N $*" >&2; }
log_verbose() { [ "${VERBOSE:-false}" = true ] && echo "$B[VERBOSE]$N $*" || :; }

log_info "Installing bun..."

if [ -d "$HOME/.bun" ]; then
  log_skip "bun: already installed (~/.bun)"
  if command -v bun >/dev/null 2>&1; then
    log_info "Version: $(bun --version)"
  fi
  log_info "Update it with: bun upgrade"
  exit 0
fi

log_info "Running the official install script..."

# ~/.bashrc と ~/.zshrc はリポジトリへのリンクなので、追記されるとリポジトリが
# 汚れる。追記は2か所で起きる。
# - 公式インストーラは PATH 上に bun が無いときだけ PATH の設定を追記する。
#   展開先を先に PATH へ通し、この分岐へ入らせない。
# - インストーラが呼ぶ bun completions は $ZDOTDIR/.zshrc（未設定なら ~/.zshrc）
#   へ補完の読み込みを追記する。追記先を一時ディレクトリへ逸らす。
#   $ZDOTDIR/.zshrc が無いと ~/.zshrc へ戻るので、空のファイルを置いておく。
#   補完は .zshrc が $BUN_INSTALL/_bun を読み込む。
export PATH="$HOME/.bun/bin:$PATH"
zdotdir=$(mktemp -d)
trap 'rm -rf "$zdotdir"' EXIT
: >"$zdotdir/.zshrc"
curl -fsSL https://bun.sh/install | ZDOTDIR="$zdotdir" bash

log_ok "bun installation complete"
echo
echo "PATH is set by ~/.config/profile.d/00-common.sh. Reload the shell to use it:"
echo "  exec \$SHELL -l"
echo "  bun --version"
