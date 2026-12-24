# SPDX-License-Identifier: Apache-2.0
"""Put the site's tools inside the docs' pages, so they share a menu, a search and a theme.

docs/ has a page for each tool with an empty <div id="tool">. This fills it with the
tool's own <div class="tool">, and the scripts after it, at the same address.
"""

import argparse
import hashlib
import html
import re
import sys
from pathlib import Path

SLOT = re.compile(r'<div id="tool">.*?</div>', re.S)
TOOL = re.compile(r'<div class="tool(?: [^"]*)?">\s*\S.*</div>.*(?=</body>)', re.S)
HERE = '<a class="current reference internal" href="#">'


def framed(shell, page, title=None):
    tool = TOOL.search(page)
    body = re.sub(r"<script\b.*?</script>", "", tool[0], flags=re.S) if tool else ""
    if not tool or len(re.findall(r"<div\b", body)) != body.count("</div>"):
        raise ValueError('no whole <div class="tool"> in the page')
    if len(SLOT.findall(shell)) != 1:
        raise ValueError('the docs page needs one <div id="tool">')
    if title:
        # the theme repeats the heading in a copy it prints
        old = html.unescape(re.search(r"<h1>([^<]*)", shell)[1])
        for tag in ("<title>", "<h1>"):
            shell = shell.replace(tag + html.escape(old), tag + html.escape(title))
    return SLOT.sub(lambda _: tool[0], shell)


def frame_corpus(site, corpus):
    """Frame the index and each protocol's page, and hash the pages as they are served."""
    shell = (site / "corpus/index.html").read_text()
    for page in sorted(corpus.glob("*.html")):
        text = page.read_text()
        title = html.unescape(re.search(r"<title>([^<]*)", text)[1])
        if page.name == "index.html":
            page.write_text(framed(shell, text))
        else:
            # the menu's corpus link leads back to the list
            page.write_text(framed(shell.replace(HERE, HERE.replace("#", "index.html")), text, title))
    sums = corpus / "corpus.sha256"
    paths = [line.split(maxsplit=1)[1] for line in sums.read_text().splitlines()]
    sums.write_text("".join(
        f"{hashlib.sha256((corpus / p).read_bytes()).hexdigest()}  {p}\n" for p in paths))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("site", type=Path, help="the built docs")
    ap.add_argument("name", help="the page under the site, as playground/lab.html, or corpus")
    ap.add_argument("source", type=Path, help="the tool's page, or the corpus directory")
    a = ap.parse_args()
    try:
        if a.name == "corpus":
            frame_corpus(a.site, a.source)
        else:
            out = a.site / a.name
            out.write_text(framed(out.read_text(), a.source.read_text()))
    except ValueError as e:
        sys.exit(f"{a.source}: {e}")


if __name__ == "__main__":
    main()
