"""Render the library's index.html: documents grouped by repository, then by folder.

usage: python3 pub_index.py <library-dir>
Environment: PUB_TITLE (page heading), PUB_LANG (en | ko).
"""
from collections import defaultdict
from html import escape
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import quote
import os
import sys

TEXT = {
    "en": {
        "title": "Document library",
        "search": "Search documents",
        "placeholder": "Repository, title or file name",
        "toc": "Repositories",
        "root": "Top level",
        "other": "Other",
        "repo_index": "Open this repository's own index",
        "empty": "No documents match.",
        "nothing": "Nothing published yet. Run: pub some-report.html",
    },
    "ko": {
        "title": "작업 문서함",
        "search": "문서 검색",
        "placeholder": "저장소, 제목 또는 파일명",
        "toc": "저장소별 목차",
        "root": "저장소 문서",
        "other": "기타",
        "repo_index": "저장소 문서 목록 열기",
        "empty": "검색 결과가 없습니다.",
        "nothing": "아직 올린 문서가 없습니다. pub 보고서.html 로 올려 보세요.",
    },
}


class _Title(HTMLParser):
    def __init__(self):
        super().__init__()
        self.inside = False
        self.parts = []

    def handle_starttag(self, tag, attrs):
        if tag == "title":
            self.inside = True

    def handle_endtag(self, tag):
        if tag == "title":
            self.inside = False

    def handle_data(self, data):
        if self.inside:
            self.parts.append(data)


def page_title(file: Path) -> str:
    if file.suffix == ".pdf":
        return file.stem
    parser = _Title()
    with file.open(encoding="utf-8", errors="replace") as stream:
        parser.feed(stream.read(32000))
    return " ".join(" ".join(parser.parts).split()) or file.stem


def page_url(path: Path) -> str:
    """Cloudflare Pages serves a.html at /a and dir/index.html at /dir/."""
    if path.name == "index.html":
        return quote(path.parent.as_posix()) + "/"
    return quote(str(path.with_suffix("") if path.suffix == ".html" else path))


def collect(root: Path, t: dict):
    docs = defaultdict(lambda: defaultdict(list))
    repo_indexes = {}
    for file in sorted(root.rglob("*")):
        rel = file.relative_to(root)
        if file.suffix not in (".pdf", ".html") or rel.as_posix() == "index.html":
            continue
        if any(p.startswith(".") for p in rel.parts):
            continue
        repo = rel.parts[0] if len(rel.parts) > 1 else t["other"]
        if len(rel.parts) == 2 and rel.name == "index.html":
            repo_indexes[repo] = page_url(rel)
            continue
        local = Path(*rel.parts[1:]) if len(rel.parts) > 1 else rel
        group = local.parts[0] if len(local.parts) > 1 else t["root"]
        docs[repo][group].append((page_title(file), page_url(rel), local.as_posix()))
    return docs, repo_indexes


def render(root: Path) -> str:
    lang = os.environ.get("PUB_LANG", "en")
    t = TEXT.get(lang, TEXT["en"])
    heading = os.environ.get("PUB_TITLE") or t["title"]
    docs, repo_indexes = collect(root, t)
    repos = sorted(set(docs) | set(repo_indexes), key=lambda r: (r == t["other"], r.casefold()))
    toc, body = [], []
    for i, repo in enumerate(repos):
        toc.append(f'<a href="#repo-{i}">{escape(repo)}</a>')
        link = f'<a href="{repo_indexes[repo]}">{escape(t["repo_index"])}</a>' if repo in repo_indexes else ""
        body.append(f'<section id="repo-{i}"><h2>{escape(repo)}</h2>{link}')
        for group, items in sorted(docs[repo].items(), key=lambda g: (g[0] != t["root"], g[0].casefold())):
            body.append(f'<details open><summary>{escape(group)} <small>{len(items)}</small></summary><ul>')
            for title, url, path in sorted(items, key=lambda x: x[0].casefold()):
                key = escape(" ".join((repo, group, title, path)).lower(), quote=True)
                body.append(f'<li data-search="{key}"><a href="{url}">{escape(title)}</a> <small>{escape(path)}</small></li>')
            body.append("</ul></details>")
        body.append("</section>")
    if not repos:
        body.append(f"<p>{escape(t['nothing'])}</p>")
    return (
        f'<!doctype html><html lang="{escape(lang)}"><head><meta charset="utf-8">'
        '<meta name="viewport" content="width=device-width,initial-scale=1">'
        '<meta name="robots" content="noindex,nofollow">'
        f"<title>{escape(heading)}</title><style>"
        ":root{color-scheme:light dark;--bg:#faf9f6;--ink:#192b2b;--muted:#5d6b68;--link:#075f53;--line:#b6c6c1}"
        "@media(prefers-color-scheme:dark){:root{--bg:#152020;--ink:#e2eee9;--muted:#9fb1ab;--link:#93dec8;--line:#475953}}"
        "*{box-sizing:border-box}body{margin:auto;max-width:58rem;padding:2rem clamp(1rem,5vw,3rem) 5rem;"
        "background:var(--bg);color:var(--ink);font:16px/1.6 system-ui,sans-serif}"
        "a{color:var(--link);text-underline-offset:3px}a:hover{text-decoration-thickness:2px}"
        "a:focus-visible,summary:focus-visible{outline:2px solid currentColor}"
        "input{font:inherit;width:100%;padding:.65rem;margin:.7rem 0;border:1px solid var(--line);border-radius:.4rem;background:transparent;color:inherit}"
        "nav{display:flex;gap:1rem;flex-wrap:wrap}section{margin-top:2.6rem;border-top:2px solid var(--line)}"
        "h1,h2{line-height:1.2}details{margin:1rem 0}summary{cursor:pointer;font-weight:650}"
        "small{font-weight:400;color:var(--muted)}li{padding:.2rem 0;overflow-wrap:anywhere}ul{margin:.4rem 0}"
        f'</style></head><body><main><h1>{escape(heading)}</h1>'
        f'<label for="q">{escape(t["search"])}</label>'
        f'<input id="q" type="search" placeholder="{escape(t["placeholder"], quote=True)}">'
        f'<nav aria-label="{escape(t["toc"], quote=True)}">' + "".join(toc) + "</nav>"
        + "".join(body)
        + f'<p id="empty" hidden>{escape(t["empty"])}</p></main><script>'
        "const q=document.getElementById('q');q.addEventListener('input',()=>{"
        "const term=q.value.trim().toLowerCase();"
        "for(const item of document.querySelectorAll('li'))item.hidden=!item.dataset.search.includes(term);"
        "for(const group of document.querySelectorAll('details')){group.hidden=!group.querySelector('li:not([hidden])');if(term)group.open=true}"
        "for(const section of document.querySelectorAll('section')){"
        "section.hidden=Boolean(term)&&!section.querySelector('li:not([hidden])')&&!section.querySelector('h2').textContent.toLowerCase().includes(term);"
        "document.querySelector('nav a[href=\"#'+section.id+'\"]').hidden=section.hidden}"
        "document.getElementById('empty').hidden=!term||Boolean(document.querySelector('section:not([hidden])'))});"
        "</script></body></html>"
    )


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("usage: pub_index.py <library-dir>")
    library = Path(sys.argv[1])
    (library / "index.html").write_text(render(library), encoding="utf-8")
