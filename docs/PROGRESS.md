# Progress

## 2026-12-11 — v0.1.0 first cut

Extracted from the author's personal `pub` script and generalized.

Done
- Config file + env overrides (`pub init` writes `~/.config/privpub/config`); no hard-coded site
- Access lock check on custom domain, `<project>.pages.dev`, `<branch>.<project>.pages.dev`,
  before and after every deploy
- `pub init` (creates the Pages project via wrangler), `pub doctor`, `pub mv` with redirect chains
- Generic index page (repo → folder groups, search, en/ko), folder bundles show only their index
- Agent skill, install script, README (en/ko), SETUP guide, offline tests (14 passing)

Next
- [ ] Pick the final name and check it is free on GitHub / npm / Homebrew
- [ ] Switch the author's own `~/bin/pub` to this repo (`install.sh`), keep the existing library
- [ ] Publish to GitHub; short demo GIF in the README
- [ ] Optional: `pub init --access` to create the Access application through the Cloudflare API
- [ ] Optional: Linux CI for `tests/run.sh`
- [ ] Ideas for a paid layer later: team library across many repos, audit log, per-folder policies
