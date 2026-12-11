# Setting up Cloudflare

About ten minutes, once. Everything here is on Cloudflare's free plan
(Zero Trust is free for up to 50 users).

## 1. Create the Pages project

```bash
wrangler login
pub init --project my-docs --site https://docs.example.com
```

`pub init` writes `~/.config/privpub/config` and creates the Pages project if it does not exist.
Nothing is deployed yet.

Recent wrangler releases, when run by an AI agent, may create a Cloudflare **Workers** project
instead of a Pages project. `pub init` asks wrangler not to (`--force`) and stops with a message
if no Pages project exists afterwards; in that case create it in the dashboard
(**Workers & Pages** → **Create** → **Pages**) and run `pub init` again.

## 2. Add the custom domain

Cloudflare dashboard → **Workers & Pages** → `my-docs` → **Custom domains** → add
`docs.example.com`. The domain's DNS must be on Cloudflare.

## 3. Lock every hostname with Access

A Pages site answers on more than one hostname. Locking only the custom domain leaves
`my-docs.pages.dev` open, so cover all of them in **one** Access application:

**Zero Trust** → **Access** → **Applications** → **Add an application** → **Self-hosted**

| Field | Value |
|---|---|
| Application name | anything, e.g. `my-docs` |
| Public hostnames | `docs.example.com`, `my-docs.pages.dev`, `*.my-docs.pages.dev` |
| Session duration | your choice (24 hours is comfortable) |

Add a policy:

| Field | Value |
|---|---|
| Action | Allow |
| Include | **Emails** → your address, or **Emails ending in** → `@yourcompany.com` |

The default login method, a one-time PIN sent by email, needs no other setup.

> The Pages setting **Settings → General → Access policy** only covers preview deployments.
> It is not enough on its own; use the application above.

## 4. Check, then publish

```bash
pub doctor            # every hostname must show "locked by Access"
pub some-report.html
```

`pub` checks the hostnames before every deploy and again right after it. A hostname that did
not exist yet (for example `*.pages.dev` before the first deploy) is checked after the deploy;
if it turns out to be public, `pub` exits with an error so you can add it to the application.

## Sharing with someone else

Add their email (or their domain) to the Access policy. They log in with a code sent to that
address. No Cloudflare account is needed on their side.

## Removing everything

Delete the Pages project and the Access application in the dashboard, then
`rm -r ~/.config/privpub ~/pub`.
