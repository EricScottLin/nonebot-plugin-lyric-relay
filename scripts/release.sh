#!/usr/bin/env bash
# 构建 + 校验 + 上传 PyPI + 验证版本，一条命令发完。
#
#   ./scripts/release.sh 0.1.1
#
# 凭证（二选一，不要写进仓库）：
#   export TWINE_PASSWORD=pypi-...
#   或 export PYPI_TOKEN_FILE=~/.pypi_token  （默认就找 ~/.pypi_token）
set -euo pipefail

PKG="nonebot-plugin-lyric-relay"
VERSION="${1:-}"
if [ -z "$VERSION" ]; then
  echo "用法: ./scripts/release.sh <版本号>   例: ./scripts/release.sh 0.1.1" >&2
  exit 2
fi

cd "$(cd "$(dirname "$0")/.." && pwd)"

# 1) 版本号必须先在 pyproject.toml 里改好，避免"发了旧代码"
if ! grep -q "^version = \"$VERSION\"" pyproject.toml; then
  echo "✗ pyproject.toml 里的 version 不是 $VERSION，先改版本号再发版" >&2
  grep -n "^version" pyproject.toml >&2
  exit 1
fi

# 2) 取 token（先看有没有，不要一上来就问用户）
TOKEN="${TWINE_PASSWORD:-}"
TOKEN_FILE="${PYPI_TOKEN_FILE:-$HOME/.pypi_token}"
if [ -z "$TOKEN" ] && [ -f "$TOKEN_FILE" ]; then
  TOKEN="$(tr -d '[:space:]' < "$TOKEN_FILE")"
fi
if [ -z "$TOKEN" ]; then
  echo "✗ 没有 PyPI token：export TWINE_PASSWORD=... 或写到 $TOKEN_FILE（chmod 600）" >&2
  exit 1
fi
echo "→ 使用 token（长度 ${#TOKEN}，前缀 ${TOKEN:0:5}…），不会回显"

# 3) 清理旧产物 → 构建 → 校验
rm -rf dist build ./*.egg-info
python -m build
twine check dist/*

# 4) 上传
TWINE_USERNAME=__token__ TWINE_PASSWORD="$TOKEN" \
  twine upload --non-interactive dist/*

# 5) 验证（PyPI 有几十秒延迟，重试几次）
echo "→ 等待 PyPI 生效…"
for i in 1 2 3 4 5 6; do
  sleep 10
  if python3 - "$PKG" "$VERSION" <<'PY'
import json, sys, urllib.request
pkg, want = sys.argv[1], sys.argv[2]
try:
    d = json.load(urllib.request.urlopen(f"https://pypi.org/pypi/{pkg}/json", timeout=20))
except Exception:
    sys.exit(1)
print(f"✓ PyPI: {d['info']['name']} {d['info']['version']}")
sys.exit(0 if d["info"]["version"] == want else 1)
PY
  then
    echo "→ 别忘了：git tag -a v$VERSION && git push origin main --tags，再建 GitHub Release"
    exit 0
  fi
done

echo "⚠ 上传完成但 PyPI JSON 还没更新到 $VERSION，稍后自行确认：https://pypi.org/project/$PKG/" >&2
exit 0
