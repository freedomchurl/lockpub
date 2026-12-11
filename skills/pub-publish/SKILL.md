---
name: pub-publish
description: 'Publish an HTML document (or a folder with its assets) to the user''s private, Access-locked docs site with the `pub` command, and return the link. Use ONLY when the user asks to upload, publish or share a document as a link, e.g. "put this on the docs site", "publish it", "give me a link", "문서함에 올려줘", "링크로 줘". Do not use just because an HTML file was created; creating stays local unless publishing is requested.'
---

# pub-publish

The user has a private document site on their own Cloudflare account, locked by Cloudflare
Access. The `pub` command copies a document into the library and deploys it. The
infrastructure already exists; do not create or reconfigure Cloudflare resources.

## Steps

1. Pick what to publish: the HTML you just made, the file the user pointed at, or a new
   single-file HTML document (inline CSS and JS, a `<title>`, readable on a phone and in dark
   mode).
2. Read it for secrets: API keys, tokens, passwords, private personal data. Remove or mask
   them. Locked does not mean local; the file goes to Cloudflare's servers.
3. Publish:
   ```bash
   pub <file.html | folder> [topic]
   ```
   - Inside a git repository the path is chosen for you (`<repo>/<path in repo>/`). Give a
     short kebab-case `topic` only when the user wants a specific folder.
   - Publishing to the same path again overwrites it; that is how documents are updated.
   - The last line printed is the document's URL.
4. Give the user the URL. Mention that the first visit asks for an email code if they have
   not logged in recently.

## Other commands

- `pub --list`: published documents
- `pub mv <old> <new>`: move a document; the old URL keeps redirecting
- `pub`: rebuild the index and redeploy
- Delete: remove the file from the library folder, then run `pub`
- `pub doctor`: diagnose setup problems

## When it fails

- `⛔ ... not behind Cloudflare Access`: the site is unlocked, so `pub` refused to deploy.
  Do not work around it. Tell the user. Use `PUB_ALLOW_PUBLIC=1` only when the user
  explicitly asks for a public document.
- `not configured yet`: the user has not run `pub init`; point them to `docs/SETUP.md`.
- wrangler authentication errors: ask the user to run `wrangler login`.
- A sandbox that blocks network access or writes to the library folder: request escalated
  permissions and run the same command.
