#!/usr/bin/env bash
# docdosum(독도섬) MCP JSON-RPC 호출 도우미. 사용: dds.sh <tool> '<json-arguments>'
# 토큰: ${DDS_TOKEN_FILE:-../.credentials/docdosum} 의 3번째 줄 (출력하지 않음)
set -euo pipefail
URL="${DDS_URL:-http://127.0.0.1:4091/mcp}"
TF="${DDS_TOKEN_FILE:-$(dirname "$0")/../../.credentials/docdosum}"
T=$(sed -n 3p "$TF" | tr -d '\r\n ')
H=(-H "Authorization: Bearer $T" -H "Content-Type: application/json" -H "Accept: application/json, text/event-stream")
SID=$(curl -s -D - -o /dev/null "${H[@]}" -d '{"jsonrpc":"2.0","id":0,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"skos-ttl","version":"1"}}}' "$URL" | tr -d '\r' | awk -F': ' 'tolower($1)=="mcp-session-id"{print $2}')
H+=(-H "Mcp-Session-Id: $SID")
curl -s "${H[@]}" -d '{"jsonrpc":"2.0","method":"notifications/initialized"}' "$URL" >/dev/null
ARGS="${2:-{\}}"
if [ "$ARGS" = "-" ]; then ARGS=$(cat); fi
printf '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"%s","arguments":%s}}' "$1" "$ARGS" | curl -s "${H[@]}" --data-binary @- "$URL"
