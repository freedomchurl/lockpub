# Progress

## 2026-12-11 — v0.1.0 first cut

Extracted from the author's personal `pub` script and generalized.

Done
- Config file + env overrides (`pub init` writes `~/.config/lockpub/config`); no hard-coded site
- Access lock check on custom domain, `<project>.pages.dev`, `<branch>.<project>.pages.dev`,
  before and after every deploy
- `pub init` (creates the Pages project via wrangler), `pub doctor`, `pub mv` with redirect chains
- Generic index page (repo → folder groups, search, en/ko), folder bundles show only their index
- Agent skill, install script, README (en/ko), SETUP guide, offline tests (14 passing)

Next
- [x] Final name: **lockpub** (2026-12-11: free on npm, Homebrew, PyPI and as a GitHub user; no repo of that name).
      The command stays `pub`; config moved to `~/.config/lockpub/`
- [x] Switch the author's own setup to this repo (symlink + config + custom index via PUB_INDEX_SCRIPT);
      checked against the old script on 8 cases: same URLs, same library, byte-identical index
- [x] Published at https://github.com/freedomchurl/lockpub (public, commits under the GitHub noreply address);
      demo GIF in the README, regenerated with `vhs docs/demo/demo.tape` (stubbed wrangler/curl)
- [ ] Optional: `pub init --access` to create the Access application through the Cloudflare API
- [ ] Optional: Linux CI for `tests/run.sh`
- [ ] `pub share <folder> <email>`: a path-scoped Access application so one folder can be shared
      without opening the whole library (the author does this by hand today)
- [x] `pub init` passes `--force` to `pages project create` (recent wrangler 4.x otherwise hands a new
      project to Workers when run by an AI agent), retries without it on older wrangler, and checks a
      Pages project really exists afterwards; project names are validated. Tests: 21 passing
- [ ] Ideas for a paid layer later: team library across many repos, audit log, per-folder policies
