# lockpub

**A private document library for the HTML your AI agents write, hosted on your own Cloudflare account.**

[한국어 README](README.ko.md)

Claude Code, Codex and Cursor now write a lot of reports, plans and dashboards as HTML.
Sharing them is awkward: a file in a repo nobody opens, a public link you regret, or a
third-party host that now holds your internal documents.

`pub` publishes them with one command:

```console
$ pub reports/q4-latency.html
https://docs.example.com/my-repo/reports/q4-latency
```

![lockpub demo](docs/demo/demo.gif)

<sub>Publish, refuse an unlocked hostname, move with a redirect. Recorded against stubbed Cloudflare calls ([docs/demo](docs/demo)).</sub>

- **Your cloud, not ours.** Documents go to a Cloudflare Pages project in *your* account,
  behind *your* Cloudflare Access policy. No lockpub server exists. Free-tier friendly.
- **Refuses to leak.** Before every deploy, `pub` checks that the custom domain,
  `<project>.pages.dev` and the preview hostname all answer with an Access login. If any is
  public, nothing is deployed.
- **Organized by repository.** A file at `my-repo/reports/x.html` is published at
  `/my-repo/reports/x`. Git worktrees land under their main repository's name. The front
  page is a searchable index grouped by repository and folder.
- **Links survive moves.** `pub mv old.html new.html` writes 301 redirects, and re-points
  older redirects, so a link shared months ago still opens the document.
- **Agent-ready.** Ships with a skill file so Claude Code or Codex publish only when you ask
  ("put this on the docs site") and hand back the link.

It is one Bash script and two small Python files with no dependencies beyond `python3`,
`curl`, `rsync`, `git` and `wrangler`.

## Quick start

You need a Cloudflare account, a domain on Cloudflare, Node.js (for `wrangler`) and Python 3.

```bash
git clone https://github.com/freedomchurl/lockpub && cd lockpub
./install.sh                         # links bin/pub into ~/.local/bin, installs the agent skill
wrangler login
pub init --project my-docs --site https://docs.example.com
```

Then lock the site with Cloudflare Access ([docs/SETUP.md](docs/SETUP.md), about five minutes in
the dashboard) and check it:

```console
$ pub doctor
✓ https://docs.example.com — locked by Access
✓ https://my-docs.pages.dev — locked by Access
✓ https://main.my-docs.pages.dev — locked by Access
All good.
```

## Usage

| Command | What it does |
|---|---|
| `pub file.html` | Publish under `<repo>/<path in repo>/`, or today's date outside a repo |
| `pub file.html topic` | Publish under `<repo>/topic/` |
| `pub some-folder/ [topic]` | Publish a folder with its images and CSS (dotfiles are skipped) |
| `pub mv old/a.html new/b.html` | Move a document and keep the old URL working |
| `pub` | Rebuild the index and redeploy |
| `pub --list` | List published documents |
| `pub doctor` | Check the setup and that every hostname is locked |
| `--dry-run` | Copy and rebuild the index without deploying |

To delete a document, remove it from the library folder (`~/pub` by default) and run `pub`.

### Configuration

`pub init` writes `~/.config/lockpub/config`. Environment variables with the same names
override it.

| Variable | Default | Meaning |
|---|---|---|
| `PUB_PROJECT` | — | Cloudflare Pages project name |
| `PUB_SITE` | — | Public base URL, e.g. `https://docs.example.com` |
| `PUB_DIR` | `~/pub` | Local library folder that is deployed as a whole |
| `PUB_TITLE` | "Document library" | Heading of the index page |
| `PUB_LANG` | `en` | Index page language: `en` or `ko` |
| `PUB_BRANCH` | `main` | Pages production branch |
| `PUB_INDEX_SCRIPT` | built-in | Your own index renderer: gets the library folder, writes `index.html` |
| `PUB_ALLOW_PUBLIC` | `0` | `1` skips the Access check. Only for documents that may be public |

### With AI agents

`install.sh` copies [`skills/pub-publish`](skills/pub-publish/SKILL.md) into
`~/.claude/skills` (Claude Code) and `~/.agents/skills` (Codex). The skill tells the agent to
publish only on request, check for secrets first, and return the URL.

## How it compares

| | lockpub | Claude / ChatGPT built-in sharing | Hosted HTML-sharing services |
|---|---|---|---|
| Where documents live | Your Cloudflare account | The AI vendor | The service's servers |
| Works across agents | Any tool that writes HTML | That vendor's own output | Usually |
| Viewers need | An email allowed by your Access policy | A seat in your org, or a public link | Depends |
| Grouped by repository, searchable | Yes | Per conversation | Varies |
| Cost | Cloudflare free tier | Included in the plan | Subscription |

If your organization already lives inside one vendor's workspace, its built-in sharing may
be all you need. lockpub is for people who want the documents to stay in infrastructure they
control.

## Security notes

- Access protects **viewing**. Anyone who can run `wrangler` with your account can deploy.
- `pub` does not scan for secrets. Do not publish API keys, tokens or personal data; the
  documents are on Cloudflare's servers even when locked.
- `robots.txt` and `noindex` are added, but the lock is what keeps documents private.

## Development

```bash
tests/run.sh      # offline; every case uses --dry-run
```

## License

MIT
