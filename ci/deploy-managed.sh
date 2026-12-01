#!/usr/bin/env bash
# Manifest 托管部署：只推本次实际要部署的文件，只删上次部署过、本次不再包含的文件。
# 从未进入 manifest 的服务端数据（上传、面板、证书、运行状态）一律不碰。
# manifest 放在远端用户主目录，不进 web 根，VCS 元数据不会到生产。
#
# 用法：
#   ci/deploy-managed.sh <source-dir> <exclude-file> [extra rsync flags...]
#
# 必需环境变量：
#   DEPLOY_HOST        user@host
#   DEPLOY_DEST        远端 web 根的绝对路径
#   DEPLOY_SSH_KEY     私钥路径
# 可选环境变量：
#   DEPLOY_TRACKED=1   用 `git ls-files` 列文件，不再遍历目录树
#   DEPLOY_PORT        SSH 端口（默认 22）
set -Eeuo pipefail
shopt -s inherit_errexit

SRC=${1:?source dir is required}
EXCL=${2:?exclude file is required}
shift 2
EXTRA=("$@")

: "${DEPLOY_HOST:?DEPLOY_HOST is required}"
: "${DEPLOY_DEST:?DEPLOY_DEST is required}"
: "${DEPLOY_SSH_KEY:?DEPLOY_SSH_KEY is required}"

PORT=${DEPLOY_PORT:-22}
STRICT=${DEPLOY_SSH_STRICT:-accept-new}
SSH=(ssh -i "$DEPLOY_SSH_KEY" -p "$PORT" -o StrictHostKeyChecking="$STRICT" -o BatchMode=yes)
SSH_STR="ssh -i $DEPLOY_SSH_KEY -p $PORT -o StrictHostKeyChecking=$STRICT -o BatchMode=yes"

SRC=$(cd "$SRC" && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

NEW="$TMP/new"
OLD="$TMP/old"
DEL="$TMP/deleted"

# Shell glob 排除模式，一行一个；`#` 起注释。
# 目录条目要带尾部 `/*`（例如 `.git/*`）。
mapfile -t PATTERNS < <(sed -e 's/[[:space:]]*#.*$//' -e '/^[[:space:]]*$/d' "$EXCL")

is_excluded() {
  local path=$1 pattern
  for pattern in "${PATTERNS[@]}"; do
    # shellcheck disable=SC2254
    case "$path" in $pattern) return 0 ;; esac
  done
  return 1
}

if [ "${DEPLOY_TRACKED:-0}" = "1" ]; then
  mapfile -d '' -t FILES < <(git -C "$SRC" ls-files -z)
else
  mapfile -d '' -t FILES < <(cd "$SRC" && find . -type f -print0 | sed -z 's|^\./||')
fi

: > "$NEW"
for f in "${FILES[@]}"; do
  is_excluded "$f" || printf '%s\n' "$f" >> "$NEW"
done

KEY=$(printf '%s' "$DEPLOY_DEST" | sha256sum | cut -c1-16)
REMOTE_MANIFEST="\$HOME/.deploy-manifests/$KEY.files"

"${SSH[@]}" "$DEPLOY_HOST" "cat \"$REMOTE_MANIFEST\" 2>/dev/null || true" > "$OLD"

LC_ALL=C sort -o "$OLD" "$OLD"
LC_ALL=C sort -o "$NEW" "$NEW"
comm -23 "$OLD" "$NEW" > "$DEL"

if [ -s "$DEL" ]; then
  echo "Removing $(wc -l < "$DEL") file(s) that are no longer deployed"
  DELETE_REMOTE="cd $(printf '%q' "$DEPLOY_DEST") && while IFS= read -r p; do case \"\$p\" in /*|*..*) continue ;; esac; rm -f -- \"\$p\"; done"
  "${SSH[@]}" "$DEPLOY_HOST" "$DELETE_REMOTE" < "$DEL"
fi

if [ -s "$NEW" ]; then
  rsync -a -s "${EXTRA[@]}" --files-from="$NEW" -e "$SSH_STR" "$SRC/" "$DEPLOY_HOST:$DEPLOY_DEST/"
else
  echo "No deployable files; nothing to upload"
fi

"${SSH[@]}" "$DEPLOY_HOST" "mkdir -p \"\$HOME/.deploy-manifests\" && cat > \"$REMOTE_MANIFEST\"" < "$NEW"
echo "Deployed $(wc -l < "$NEW") file(s) to $DEPLOY_DEST"
