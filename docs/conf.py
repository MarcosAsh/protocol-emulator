# The site at marcosash.github.io/protocol-emulator, built by pages.yaml.
import re
import subprocess
import sys
from pathlib import Path


project = "protocol-emulator"
copyright = "2026, Marcos Ashton Iglesias"
author = "Marcos Ashton Iglesias"

extensions = ["myst_parser", "sphinx_copybutton"]

source_suffix = {".md": "markdown"}
root_doc = "index"
# info.md is Tiny Tapeout's datasheet, rendered through datasheet.md
exclude_patterns = ["_build", "info.md"]
myst_heading_anchors = 3

html_theme = "sphinx_book_theme"
templates_path = ["_templates"]
html_static_path = ["_static"]
html_css_files = ["tools.css", "custom.css"]
html_js_files = ["extra.js"]
html_title = "protocol-emulator"
html_logo = "cat.svg"
html_favicon = "cat.svg"
html_theme_options = {
    "show_toc_level": 2,
    "repository_url": "https://github.com/MarcosAsh/protocol-emulator",
    "use_repository_button": True,
    "navigation_with_keys": False,
    # a button up there takes over the phone menu's
    "navbar_persistent": [],
    "use_download_button": False,
}


def lin_traces(app, error):
    if error is None and app.builder.name == "html":
        plot = Path(app.srcdir).parent / "test/lin_followup/plot.py"
        subprocess.run([sys.executable, plot, app.outdir], check=True)


# an icon in the theme's fontawesome.js: "name":[width,height,[aliases],"code",path]
ICON = re.compile(r'"?([\w-]+)"?:\[\d+,\d+,\[([^\]]*)\],"[0-9a-f]+",(?:"[^"]*"|\[[^\]]*\])\],?')


def trim_icons(app, error):
    """Drops the icons no page or script uses, most of a 1.5 MB script."""
    if error is not None or app.builder.name != "html":
        return
    out = Path(app.outdir)
    bundle = out / "_static/scripts/fontawesome.js"
    used = set()
    for path in [*out.rglob("*.html"), *out.rglob("*.js")]:
        if path != bundle:
            used.update(re.findall(r"\bfa-([\w-]+)", path.read_text(encoding="utf-8")))
    kept = set()

    def keep(icon):
        names = {icon[1], *re.findall(r'"([\w-]+)"', icon[2])}
        kept.update(names & used)
        return icon[0] if names & used else ""

    text = ICON.sub(keep, bundle.read_text(encoding="utf-8"))
    if "magnifying-glass" not in kept:
        raise RuntimeError("fontawesome.js has changed its layout, update ICON in docs/conf.py")
    bundle.write_text(text, encoding="utf-8")


def setup(app):
    app.connect("build-finished", lin_traces)
    app.connect("build-finished", trim_icons)
