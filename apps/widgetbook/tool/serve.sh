#!/usr/bin/env bash
# Serves the built catalog (build/web) on this machine's Tailscale address, so a phone
# or another computer on the tailnet can open it; falls back to 127.0.0.1 off the tailnet.
# Usage: tool/serve.sh [first port, default 8790]   (run from anywhere; runs in the foreground)
set -euo pipefail

readonly default_port=8790
web_dir="$(cd "$(dirname "$0")/.." && pwd)/build/web"
readonly web_dir

if [[ ! -f "$web_dir/index.html" ]]; then
  echo "serve.sh: $web_dir/index.html is missing; run 'flutter build web' in widgetbook/ first" >&2
  exit 1
fi

# The first IPv4 address in Tailscale's 100.64.0.0/10 range.
tailnet_ip() {
  { ifconfig 2>/dev/null || ip -4 addr 2>/dev/null; } |
    grep -oE 'inet (addr:)?100\.[0-9]+\.[0-9]+\.[0-9]+' | grep -oE '100\.[0-9.]+' |
    awk -F. '$2 >= 64 && $2 <= 127 { print; exit }'
}

host="$(tailnet_ip || true)"
if [[ -z "$host" ]]; then
  host=127.0.0.1
  echo "serve.sh: no Tailscale address found; serving on this machine only" >&2
fi

port="${1:-$default_port}"
while lsof -nP -iTCP:"$port" -sTCP:LISTEN >/dev/null 2>&1; do
  port=$((port + 1))
done

echo "Catalog: http://$host:$port/"
# The app fetches every font at once. The five waiting connections of `python3 -m http.server`
# are too few: the rest are reset, and icons draw as empty boxes.
exec python3 -c '
import functools, http.server, sys

class CatalogServer(http.server.ThreadingHTTPServer):
    request_queue_size = 256

host, port, folder = sys.argv[1:]
handler = functools.partial(http.server.SimpleHTTPRequestHandler, directory=folder)
CatalogServer((host, int(port)), handler).serve_forever()
' "$host" "$port" "$web_dir"
