#!/usr/bin/env bash
# 用法: 端口 + 管道传入完整 curl
#   xclip -o | ./curl_to_local.sh 8000
# 或: 端口 + -- + 完整 curl 参数
#   ./curl_to_local.sh 8000 -- curl 'https://...' -H '...'

set -e
PORT="${1:-8000}"

# 判断是否用“参数形式”：第二个参数是 --，且后面还有内容
if [[ "$2" == "--" ]] && [[ -n "$3" ]]; then
  shift 2
  CURL_LINE="$*"
else
  # 否则从 stdin 读（管道）
  CURL_LINE=$(cat)
fi

if [[ -z "$CURL_LINE" ]]; then
  echo "usage: xclip -o | $0 <port>   OR   $0 <port> -- curl '...' -H '...'"
  exit 1
fi

if ! echo "$CURL_LINE" | grep -qE '^\s*curl\s'; then
  echo "Error: input must be a curl command (start with 'curl')."
  echo "Got: $(echo "$CURL_LINE" | head -c 120)..."
  exit 1
fi
if ! echo "$CURL_LINE" | grep -qE 'https?://'; then
  echo "Error: no http(s) URL in command."
  exit 1
fi

# 只替换 URL 里的 host：http(s)://任意非/字符 → http(s)://localhost:PORT
CURL_LINE=$(echo "$CURL_LINE" | sed -E \
  's|(https?)://[^/[:space:]'"'"']+|\1://localhost:'"$PORT"'|')

# 本地一般用 http
CURL_LINE=$(echo "$CURL_LINE" | sed 's|https://localhost:|http://localhost:|')

echo ">>> Executing (host -> localhost:${PORT}):"
echo "$CURL_LINE"
echo ">>>"
eval "$CURL_LINE"
