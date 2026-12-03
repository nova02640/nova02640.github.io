#!/usr/bin/env bash
# 本地构建：自动兜底「没有 AVX 的老 CPU」。
#
# Astro 7 用 rolldown（Rust）打包，官方 linux-x64 二进制需要 AVX；Celeron J1900
# 这类 Silvermont CPU 会直接 Illegal instruction（退出码 132）。这里先正常构建，
# 一旦检测到 132 就临时装 WASM 绑定重来——不写进 package.json，避免 CI 的
# `astro check` 撞上 emnapi 版本冲突。
set -uo pipefail
cd "$(dirname "$0")/.."

# 用 Hermes 工具链里的 Node/pnpm：系统 Node 20 不被 Astro 7 支持（要求 >= 22）
for d in "$HOME"/tools/node-*-linux-x64/bin "$HOME"/tools/pnpm-*-linux-x64/bin; do
  [ -d "$d" ] && PATH="$d:$PATH"
done
export PATH

LOG=/data/hermes/var/tmp/astro-build-local.log
mkdir -p "$(dirname "$LOG")"

echo "→ 尝试原生构建…"
pnpm exec astro build >"$LOG" 2>&1
rc=$?

if [ "$rc" -eq 0 ]; then
  tail -3 "$LOG"
  exit 0
fi

if [ "$rc" -ne 132 ]; then
  echo "构建失败（退出码 $rc），按原样报错：" >&2
  tail -30 "$LOG" >&2
  exit "$rc"
fi

VERSION=$(grep -oE 'rolldown@[0-9]+\.[0-9]+\.[0-9]+' pnpm-lock.yaml | head -1 | cut -d@ -f2)
echo "→ 检测到 Illegal instruction（CPU 无 AVX），用 rolldown ${VERSION} 的 WASM 绑定重建…"
# pnpm 12 已移除 --no-save：先装上、构建，再把 package.json / lockfile 还原，
# 依赖只留在 node_modules 里（CI 用原生绑定，不能被这个包污染）。
pnpm add -D "@rolldown/binding-wasm32-wasi@${VERSION}" >/dev/null 2>&1
NAPI_RS_FORCE_WASI=true pnpm exec astro build 2>&1 | tail -5
rc=${PIPESTATUS[0]}
git checkout -- package.json pnpm-lock.yaml 2>/dev/null
exit "$rc"
