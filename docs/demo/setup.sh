# Sourced by demo.tape. Builds a throwaway sandbox where `wrangler` and `curl` are stubs,
# so the recording shows lockpub's real output without touching Cloudflare.
# Hosts listed in $DEMO/public answer like an unlocked site; all others like Access.
REPO="$(pwd -P)"
DEMO="$(mktemp -d "${TMPDIR:-/tmp}/lockpub-demo.XXXXXX")"
export HOME="$DEMO/home" PATH="$DEMO/bin:$REPO/bin:$PATH" DEMO
mkdir -p "$DEMO/bin" "$HOME/.config/lockpub" "$HOME/my-repo/reports"
cat > "$DEMO/bin/wrangler" <<'STUB'
#!/usr/bin/env bash
case "$1" in whoami) echo "You are logged in." ;; pages) echo "✨ Deployment complete!" ;; esac
STUB
cat > "$DEMO/bin/curl" <<'STUB'
#!/usr/bin/env bash
url="${!#}"; host="${url#https://}"; host="${host%%/*}"
if grep -qx "$host" "$DEMO/public" 2>/dev/null; then printf '200 '
else printf '302 https://example.cloudflareaccess.com/cdn-cgi/access/login'; fi
STUB
chmod +x "$DEMO/bin/"*
printf 'PUB_PROJECT=my-docs\nPUB_SITE=https://docs.example.com\n' > "$HOME/.config/lockpub/config"
git -C "$HOME/my-repo" init -q
printf '<title>Q4 latency report</title><h1>Q4 latency</h1>' > "$HOME/my-repo/reports/q4-latency.html"
cd "$HOME"
export PS1='$ '
# Called hidden from demo.tape: unlock one hostname, then erase the command's own line.
demo_unlock() { echo my-docs.pages.dev > "$DEMO/public"; printf '\033[1A\033[2K\r'; }
demo_relock() { rm -f "$DEMO/public"; clear; }
