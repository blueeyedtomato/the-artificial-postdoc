"""Rebuild the two static pages from Markdown with Python 3 and Pandoc 3."""
from pathlib import Path
from html import escape
import subprocess

root = Path(__file__).resolve().parent
home = "https://blueeyedtomato.github.io/the-artificial-postdoc/"
label = "Photonic bandgap challenge"
source = (root / "blog.md").read_text(encoding="utf-8")
title = source.splitlines()[0][2:]
citation = f'John Wyrwas. “{title}” The Artificial Postdoc (2026).'
paper_citation = ('John Wyrwas. “Complete photonic bandgaps at arbitrarily small refractive-index contrast.” '
                  'Zenodo preprint (2026). Candidate solution, not peer reviewed.')

def convert(part):
    html = subprocess.check_output(
        ["pandoc", "-f", "gfm", "-t", "html", "--wrap=none"], input=part, text=True
    )
    return html.replace('href="CHALLENGE.md"', 'href="challenge.html"').replace(
        'href="blog.md"', 'href="index.html"').replace('10⁶³', '10<sup>63</sup>')

def wrap(body, board=False):
    heading = label if board else title
    description = ("Compare specific designs at a refractive-index ratio of 1.50. Share a stronger bound, a Lean proof or a reproducible correction." if board else
        "How similar can two transparent materials be and still block a band of light in every direction? In one proposed proof, a single repeat of the pattern would dwarf the observable universe.")
    nav = ('<a href="index.html">Read the note</a><a href="#share-an-entry">Enter</a>' if board else
        '<a href="#how-big-is-one-repeat">Try it</a><a href="challenge.html">Challenge</a><a href="#cite">Cite</a>')
    return f'''<!doctype html>
<html lang="en"><head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="theme-color" content="#fbfaf4">
<meta name="author" content="John Wyrwas">
<meta name="description" content="{escape(description)}">
<meta property="og:type" content="article">
<meta property="og:site_name" content="The Artificial Postdoc">
<meta property="og:title" content="{escape(heading)}">
<meta property="og:description" content="{escape(description)}">
<title>{escape(heading)} · The Artificial Postdoc</title>
<link rel="stylesheet" href="note.css">
<script defer src="note.js"></script>
</head>
<body id="top">
<a class="skip" href="#note">Skip to article</a>
<header><a class="brand" href="{home}"><svg viewBox="0 0 46 34" aria-hidden="true" fill="none" stroke="#233b93" stroke-width="2.3"><ellipse cx="23" cy="17" rx="7" ry="16" transform="rotate(-42 23 17)"/><ellipse cx="23" cy="17" rx="7" ry="16" transform="rotate(42 23 17)"/><path d="M1 17h44"/><circle cx="23" cy="17" r="4" fill="#ed522a" stroke="#fbfaf4" stroke-width="1.4"/></svg><span>The <i>Artificial</i> Postdoc<b>.</b></span></a>
<nav aria-label="On this site">{nav}</nav></header>
<main id="note">{body}</main>
<footer><a href="{home}">The Artificial Postdoc</a><a href="photonic-bandgap.pdf">Paper</a><a href="lean/README.md">Lean</a><a href="#top">Back to top ↑</a></footer>
</body></html>'''

def page(n, name, main):
    return f'''<section class="sheet s{n}"><div class="folio"><span>The <i>Artificial</i> Postdoc<b>.</b></span><small>{name} &nbsp; / &nbsp; 0{n}</small></div>
{main}
<div class="foot"><span>The Artificial Postdoc</span><span>Candidate solution &nbsp; · &nbsp; Not peer reviewed</span></div></section>'''

slider = '''<aside class="demo" aria-labelledby="demo-title">
<div class="demo-head"><div><div class="kicker">Try the size bound</div><label id="demo-title" for="contrast">Index difference of <strong id="parts">1 part in 1,000,000</strong></label></div><button type="button" id="reset">Reset</button></div>
<input aria-describedby="size-explain" id="contrast" type="range" min="2" max="9" value="6" step="1">
<div class="scale"><span>More different</span><span>More alike</span></div>
<output for="contrast" aria-live="polite"><span id="waves">31.25</span> wavelengths <span class="equiv">≈ <span id="length">15.62</span> µm</span></output>
<p id="size-explain">The calculation rules out cubes smaller than this. It assumes a wavelength of 500 nm in the material with the lower index. The slider shows the difference relative to that index.</p>
<details><summary>See the calculation</summary>
<p>Divide the larger index by the smaller one to get ρ. Set δ = ρ − 1. In wavelengths, equation (16) gives the lower bound (∛(1 + 2ρ/δ) − 1)/(4ρ). Multiply by 0.5 to convert to micrometers here. The equality case δ = 0 lies outside the formula.</p></details>
<noscript>The initial example uses a one-part-per-million difference. Enable JavaScript to change it.</noscript>
</aside>'''
def sample(n):
    rho = 1 + 1/n
    waves = ((1+2*rho*n)**(1/3)-1)/(4*rho)
    return f'<tr><td>1 in {n:,}</td><td>{waves:.2f}</td><td>{waves/2:.2f} µm</td></tr>'

slider += ('''<div class="printonly examples"><table>
<caption>Proposed lower bound on a repeating cube’s side at 500 nm</caption>
<thead><tr><th>Relative index difference</th><th>Wavelengths</th><th>Side length</th></tr></thead>
<tbody>''' + ''.join(sample(n) for n in [1000, 1000000, 1000000000]) + '</tbody></table></div>')
pages = [convert(p) for p in source.split("<!-- page -->")]
intro, middle, end = pages
intro = intro.split('</p>',1)[1]
intro = f'''<div class="hero"><div><div class="kicker">Optics &amp; AI &nbsp; / &nbsp; Research note &nbsp; / &nbsp; 2026</div><h1>{title.replace("stop a color of light?", "<em>stop a color of light?</em>")}</h1>
<div class="status">Candidate solution · Not peer reviewed</div></div>
<figure><img src="layers.svg" alt="A stack of transparent layers sends back a faint reflection from each surface." width="480" height="292"><figcaption>An ordinary layered mirror, not the proposed three-dimensional pattern.</figcaption></figure></div>
<div class="reading">{intro}</div>'''
middle = '<div class="reading">'+middle.replace('<!-- slider -->', slider)+'</div>'
end = end.replace('id="the-challenge"', 'id="challenge"')
end = end.replace('<h2 id="who-did-what">', '<a class="button main" href="challenge.html">See the board and enter →</a><h2 id="who-did-what">')
end = end.replace('<p>If you quote', '<section id="cite"><p>If you quote')
end = end.replace('<p><a href="photonic-bandgap.pdf">Paper</a>', f'''<div class="copyrow">
<button class="copy" data-text="{escape(citation)}">Copy article citation</button>
<button class="copy" data-paper="true" data-text="{escape(paper_citation)}">Copy paper citation</button>
<button class="copy" data-quote="true">Copy quote with credit</button>
<span role="status" id="copied"></span></div></section><p class="resources"><a href="photonic-bandgap.pdf">Paper</a>''')
end = '<div class="reading">'+end+'''<p class="resources"><a href="article.pdf">Printable article</a> · <a href="sources.md">Sources</a></p></div>'''
post = page(1,"The question",intro)+page(2,"The calculation",middle)+page(3,"The challenge",end)
(root/'index.html').write_text(wrap(post),encoding='utf-8')
board = convert((root/'CHALLENGE.md').read_text(encoding='utf-8'))
board = board.replace('<table>', '<div class="tablewrap"><table>').replace('</table>','</table></div>')
board = board.replace('<h1 ', '<div class="kicker">The Artificial Postdoc &nbsp; / &nbsp; Open problem</div><h1 ')
board = board.replace('<p>If you use the challenge,', '''<div class="copyrow"><button data-entry="true" class="copy">Copy entry template</button><span role="status" id="copied"></span></div><p>If you use the challenge,''')
(root/'challenge.html').write_text(wrap('<article class="reading board">'+board+'</article>', True),encoding='utf-8')


def print_pdf():
    """Typeset the local article with headless Chromium. No network server is needed."""
    import os
    import shutil
    from urllib.parse import urlsplit
    import pymupdf
    from playwright.sync_api import sync_playwright

    origin = "http://localhost/"
    allowed = {"index.html", "note.css", "note.js", "layers.svg"}
    allowed.update("fonts/" + p.name for p in (root / "fonts").glob("*.ttf"))

    def local_only(route):
        url = route.request.url
        name = urlsplit(url).path.lstrip("/")
        if url.startswith(origin) and name in allowed:
            route.fulfill(path=root / name)
        else:
            route.abort()

    with sync_playwright() as pw:
        chrome = os.environ.get("CHROME_BIN") or shutil.which("chromium") or shutil.which("google-chrome")
        browser = pw.chromium.launch(executable_path=chrome, headless=True)
        tab = browser.new_page(service_workers="block")
        tab.route("**/*", local_only)
        tab.emulate_media(media="print")
        tab.goto(origin + "index.html")
        tab.evaluate("document.fonts.ready")
        tab.evaluate("""() => {
          for (const a of Array.from(document.links)) {
            if (a.origin === location.origin) a.removeAttribute("href");
          }
          if (![...document.images].every(im => im.naturalWidth > 0))
            throw new Error("Missing illustration");
          if (![...document.fonts].some(f => f.status === "loaded"))
            throw new Error("Missing article fonts");
        }""")
        gaps = tab.locator(".sheet").evaluate_all("""sheets => sheets.map(s =>
            s.querySelector(".foot").getBoundingClientRect().top -
            s.querySelector(".reading").getBoundingClientRect().bottom)""")
        print("Clearance above each footer (CSS pixels):", [round(g, 1) for g in gaps])
        if len(gaps) != 3 or min(gaps) < 6:
            raise RuntimeError("Check article pagination before exporting")
        pdf = tab.pdf(prefer_css_page_size=True, print_background=True,
                      display_header_footer=False, tagged=True)
        browser.close()

    # Set bibliographic metadata and bookmarks during export. Chromium supplies all content.
    with pymupdf.open(stream=pdf, filetype="pdf") as doc:
        if len(doc) != 3:
            raise RuntimeError("Expected three pages")
        doc.set_metadata(dict(title=title, author="John Wyrwas",
                              subject="The Artificial Postdoc · Candidate solution, not peer reviewed"))
        doc.set_toc([[1, "The question", 1], [1, "The calculation", 2],
                     [1, "Lean checks and the challenge", 3]])
        doc.save(root / "article.pdf", garbage=4, deflate=True)
    print("article.pdf exported, 3 pages")


if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--print-pdf", action="store_true", help="Also print the article in headless Chromium")
    if parser.parse_args().print_pdf:
        print_pdf()
