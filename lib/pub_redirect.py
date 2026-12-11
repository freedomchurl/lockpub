"""Record a move in the library's Cloudflare Pages _redirects file.

usage: python3 pub_redirect.py <library-dir> <old-rel-path> <new-rel-path>

Adds 301 rules from the old URL to the new one and rewrites earlier rules that
pointed at the old URL, so links shared before any number of moves keep working.
"""
from pathlib import Path
from urllib.parse import quote
import sys


def forms(rel: str):
    """Raw and percent-encoded spellings, so non-ASCII paths match either way."""
    return sorted({rel, quote(rel)})


def file_rules(old: str, new: str):
    old_bare = old[: -len(".html")] if old.endswith(".html") else old
    new_bare = new[: -len(".html")] if new.endswith(".html") else new
    dest = "/" + quote(new_bare)
    sources = set()
    for f in forms(old):
        sources.add("/" + f)
    for f in forms(old_bare):
        sources.add("/" + f)
    return [(s, dest) for s in sorted(sources)], "/" + quote(old_bare), dest


def dir_rules(old: str, new: str):
    dest = "/" + quote(new) + "/"
    rules = []
    for f in forms(old):
        rules.append((f"/{f}", dest))
        rules.append((f"/{f}/", dest))
        rules.append((f"/{f}/*", dest + ":splat"))
    return rules, "/" + quote(old) + "/", dest


def main(library: Path, old: str, new: str) -> None:
    old, new = old.strip("/"), new.strip("/")
    is_dir = (library / new).is_dir()
    rules, old_dest, dest = dir_rules(old, new) if is_dir else file_rules(old, new)

    redirects = library / "_redirects"
    lines = redirects.read_text(encoding="utf-8").splitlines() if redirects.exists() else []

    # Point earlier rules that led to the old location straight at the new one.
    updated = []
    for line in lines:
        parts = line.split()
        if len(parts) >= 2 and not line.lstrip().startswith("#"):
            if parts[1] == old_dest:
                parts[1] = dest
            elif is_dir and parts[1].startswith(old_dest):
                parts[1] = dest + parts[1][len(old_dest):]
            line = " ".join(parts)
        updated.append(line)

    taken = {l.split()[0] for l in updated if l.split() and not l.lstrip().startswith("#")}
    updated += [f"{src} {dst} 301" for src, dst in rules if src not in taken]
    redirects.write_text("\n".join(updated).strip() + "\n", encoding="utf-8")


if __name__ == "__main__":
    if len(sys.argv) != 4:
        sys.exit("usage: pub_redirect.py <library-dir> <old> <new>")
    main(Path(sys.argv[1]), sys.argv[2], sys.argv[3])
