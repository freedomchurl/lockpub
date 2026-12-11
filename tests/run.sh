#!/usr/bin/env bash
# Offline tests: every run uses --dry-run, so nothing touches the network or Cloudflare.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
PUB="$ROOT/bin/pub"
T="$(mktemp -d "${TMPDIR:-/tmp}/privpub-test.XXXXXX")"
trap 'rm -rf "$T"' EXIT
export PUB_CONFIG="$T/config" PUB_DIR="$T/lib" PUB_SITE="https://docs.example.com" PUB_PROJECT="example-docs"
pass=0
ok() { pass=$((pass+1)); echo "ok - $1"; }
fail() { echo "FAIL - $1" >&2; exit 1; }

# A fake repo with a report two folders deep.
mkdir -p "$T/myrepo/reports/q4" && git -C "$T/myrepo" init -q
printf '<title>Q4 Report</title><h1>hi</h1>' > "$T/myrepo/reports/q4/summary.html"

out="$("$PUB" --dry-run "$T/myrepo/reports/q4/summary.html" 2>/dev/null)"
[ -f "$PUB_DIR/myrepo/reports/q4/summary.html" ] || fail "file copied under repo/relative path"
ok "repo file lands under <repo>/<relative path>"
[ "$out" = "https://docs.example.com/myrepo/reports/q4/summary" ] || fail "url printed ($out)"
ok "prints the extension-less Pages URL"
grep -q 'Q4 Report' "$PUB_DIR/index.html" || fail "index lists title"
ok "index lists the document title"
grep -q 'Disallow: /' "$PUB_DIR/robots.txt" || fail "robots.txt"
ok "robots.txt blocks crawlers"

# Explicit topic inside a repo is nested under the repo name.
"$PUB" --dry-run "$T/myrepo/reports/q4/summary.html" plans >/dev/null 2>&1
[ -f "$PUB_DIR/myrepo/plans/summary.html" ] || fail "topic under repo"
ok "explicit topic is nested under the repo"

# Outside any repo: date folder by default.
mkdir -p "$T/loose" && printf '<title>Loose</title>' > "$T/loose/note.html"
(cd "$T" && "$PUB" --dry-run "$T/loose/note.html" >/dev/null 2>&1)
[ -f "$PUB_DIR/$(date +%Y-%m-%d)/note.html" ] || fail "date folder"
ok "outside a repo it uses today's date"

# Directory bundle: index only, not every inner page.
mkdir -p "$T/myrepo/deck/assets" && printf '<title>Deck</title>' > "$T/myrepo/deck/index.html"
printf '<title>Slide 2</title>' > "$T/myrepo/deck/two.html"; : > "$T/myrepo/deck/.secret"
"$PUB" --dry-run "$T/myrepo/deck" talks >/dev/null 2>&1
[ -f "$PUB_DIR/myrepo/talks/deck/index.html" ] || fail "dir bundle copied"
[ ! -e "$PUB_DIR/myrepo/talks/deck/.secret" ] || fail "dotfiles excluded"
ok "folders are copied without dotfiles"
grep -q '>Deck<' "$PUB_DIR/index.html" && grep -q 'Slide 2' "$PUB_DIR/index.html" || fail "every page listed"
ok "every page of a published folder is listed"

# A custom index renderer replaces the built-in one.
printf 'import sys,pathlib\npathlib.Path(sys.argv[1],"index.html").write_text("CUSTOM")\n' > "$T/custom.py"
PUB_INDEX_SCRIPT="$T/custom.py" "$PUB" --dry-run >/dev/null 2>&1
[ "$(cat "$PUB_DIR/index.html")" = "CUSTOM" ] || fail "custom index"
ok "PUB_INDEX_SCRIPT swaps in a custom index renderer"

# Works when called through a symlink (as install.sh sets it up).
mkdir -p "$T/bin" && ln -s "$PUB" "$T/bin/pub"
"$T/bin/pub" --dry-run >/dev/null 2>&1 || fail "symlinked pub"
ok "runs through a symlink"

# Path traversal is refused.
if "$PUB" --dry-run "$T/loose/note.html" "../escape" >/dev/null 2>&1; then fail "traversal allowed"; fi
ok "refuses ../ in the topic"

# mv keeps old links working, including chains of moves.
"$PUB" --dry-run mv "myrepo/plans/summary.html" "myrepo/archive/summary.html" >/dev/null 2>&1
[ -f "$PUB_DIR/myrepo/archive/summary.html" ] && [ ! -e "$PUB_DIR/myrepo/plans/summary.html" ] || fail "mv moved"
grep -qx '/myrepo/plans/summary /myrepo/archive/summary 301' "$PUB_DIR/_redirects" || fail "redirect bare"
grep -qx '/myrepo/plans/summary.html /myrepo/archive/summary 301' "$PUB_DIR/_redirects" || fail "redirect .html"
ok "mv writes 301 rules for both URL forms"
"$PUB" --dry-run mv "myrepo/archive/summary.html" "myrepo/old/summary.html" >/dev/null 2>&1
grep -qx '/myrepo/plans/summary /myrepo/old/summary 301' "$PUB_DIR/_redirects" || fail "chain flattened"
ok "a second move re-points the first link"

# Non-ASCII paths get raw and encoded rules.
mkdir -p "$PUB_DIR/안내" && printf '<title>가이드</title>' > "$PUB_DIR/안내/사용법.html"
"$PUB" --dry-run mv "안내/사용법.html" "guide/usage.html" >/dev/null 2>&1
grep -qx '/안내/사용법 /guide/usage 301' "$PUB_DIR/_redirects" || fail "raw korean"
grep -q '^/%EC%95%88%EB%82%B4/' "$PUB_DIR/_redirects" || fail "encoded korean"
ok "non-ASCII moves get raw and percent-encoded rules"

# Korean UI.
PUB_LANG=ko "$PUB" --dry-run >/dev/null 2>&1
grep -q '작업 문서함' "$PUB_DIR/index.html" || fail "ko title"
ok "PUB_LANG=ko renders the Korean index"

# Unconfigured real deploy is refused with a hint.
if env -u PUB_SITE -u PUB_PROJECT "$PUB" "$T/loose/note.html" >/dev/null 2>"$T/err"; then fail "deploy without config"; fi
grep -q 'pub init' "$T/err" || fail "init hint"
ok "refuses to deploy before pub init"

# pub init with a fake wrangler (no network). FAKE_WRANGLER: new | old | delegate.
mkdir -p "$T/fakebin"
cat > "$T/fakebin/wrangler" <<'FAKE'
#!/usr/bin/env bash
echo "$*" >> "$FW_STATE.calls"
case "$1 $2 $3" in
  "pages project list") cat "$FW_STATE" 2>/dev/null; exit 0 ;;
  "pages project create")
    case " $* " in *" --force "*)
      [ "$FAKE_WRANGLER" = old ] && { echo "✘ [ERROR] Unknown argument: force" >&2; exit 1; } ;;
    esac
    [ "$FAKE_WRANGLER" = delegate ] && { echo "Delegating to ... Cloudflare Workers"; exit 0; }
    echo "│ $4 │ $4.pages.dev │" >> "$FW_STATE"; echo "✨ Created $4"; exit 0 ;;
esac
exit 1
FAKE
chmod +x "$T/fakebin/wrangler"
init_with() { # mode -> runs pub init for project "fresh-docs" in a clean state
  rm -f "$T/fw" "$T/fw.calls" "$T/initcfg"
  [ -n "${2:-}" ] && printf '%s\n' "$2" > "$T/fw"
  PATH="$T/fakebin:$PATH" FW_STATE="$T/fw" FAKE_WRANGLER="$1" PUB_CONFIG="$T/initcfg" \
    env -u PUB_PROJECT -u PUB_SITE "$PUB" init --project fresh-docs --site https://docs.example.com/ \
    >"$T/init.out" 2>&1
}
init_with new || fail "init (new wrangler)"
grep -q 'pages project create fresh-docs --production-branch main --force' "$T/fw.calls" || fail "--force passed"
grep -qx 'PUB_SITE=https://docs.example.com' "$T/initcfg" || fail "config written"
ok "init creates a Pages project with --force and writes the config"
init_with old || fail "init (old wrangler)"
[ "$(grep -c 'pages project create' "$T/fw.calls")" = 2 ] && tail -n1 "$T/fw.calls" | grep -qv -- '--force' \
  || fail "retry without --force"
ok "init retries without --force on wrangler that rejects it"
if init_with delegate; then fail "delegated create accepted"; fi
grep -q 'Workers project instead' "$T/init.out" || fail "delegate hint"
ok "init fails loudly if no Pages project was created"
init_with new "│ fresh-docs-old │ fresh-docs-old.pages.dev │" || fail "init with similar name"
grep -q 'pages project create' "$T/fw.calls" || fail "similar name mistaken for existing"
init_with new "│ fresh-docs │ fresh-docs.pages.dev │" || fail "init existing"
! grep -q 'pages project create' "$T/fw.calls" || fail "existing project re-created"
ok "init matches the existing project name exactly"
if PUB_CONFIG="$T/initcfg" "$PUB" init --project 'Bad_Name' --site https://docs.example.com >/dev/null 2>&1; then
  fail "bad project name accepted"; fi
ok "init rejects names Pages would not accept"

echo "all $pass tests passed"
