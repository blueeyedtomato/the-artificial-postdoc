"""Build the article, challenge, preprint landing page and citation downloads."""
from pathlib import Path
from html import escape
import json
import re
import subprocess

root = Path(__file__).resolve().parent
home = "https://blueeyedtomato.github.io/the-artificial-postdoc/"
label = "Photonic bandgap challenge"
source = (root / "blog.md").read_text(encoding="utf-8")
title = source.splitlines()[0][2:]
citation = f'John Wyrwas. “{title}” The Artificial Postdoc (2026).'
# One scholarly landing page, in the same directory as its full-text PDF.
base = home + 'photonic-bandgap/'
paper_url = base + 'paper.html'
pdf_url = base + 'photonic-bandgap.pdf'
issued = '2026-12-15'
author = 'John Wyrwas'
tex = (root/'photonic-bandgap.tex').read_text(encoding='utf-8')
paper_title = re.search(r'pdftitle=\{([^}]+)\}', tex).group(1)
abstract = ' '.join(tex.split('Abstract.}', 1)[1].split('\n\n', 1)[0].split())
if '\\' in abstract or not abstract.endswith('.'):
    raise ValueError("Check the conversion of the LaTeX abstract to plain text")
references = (root/'CITATION.bib').read_text(encoding='utf-8')
bib = re.search(r'^@unpublished\{Wyrwas2026Bandgap,.*?^\}', references, re.M | re.S).group(0)
doi = re.search(r'doi\s*=\s*\{([^}]+)\}', bib).group(1)
doi_url = 'https://doi.org/' + doi
if paper_title not in bib or doi_url not in tex or f'pdfauthor={{{author}}}' not in tex:
    raise ValueError("Check the preprint title, author and DOI against the source")
paper_citation = f'{author}. “{paper_title}.” Zenodo preprint ({issued[:4]}). Candidate solution, not peer reviewed.'

def structured(data):
    # A literal less-than sign must never close a script element in text.
    payload = json.dumps({'@context': 'https://schema.org', **data}, indent=2,
                         ensure_ascii=False).replace('<', r'\u003c')
    return '<script type="application/ld+json">\n' + payload + '\n</script>'

def write_paper_page():
    subjects = ['Photonic bandgaps', 'Photonic crystals', 'Refractive-index contrast',
                'Maxwell equations', 'Mathematical optics', 'Periodic media', 'Spectral theory']
    description = ('John Wyrwas proposes a complete three-dimensional photonic band gap at '
                   'every refractive-index ratio above one. Preprint, not peer reviewed.')
    person = {'@type': 'Person', 'name': author}
    record = structured({
        '@type': 'ScholarlyArticle', '@id': paper_url + '#preprint',
        'name': paper_title, 'headline': paper_title, 'url': paper_url, 'sameAs': doi_url,
        'author': person, 'datePublished': issued, 'inLanguage': 'en',
        'publisher': {'@type': 'Organization', 'name': 'Zenodo'},
        'creativeWorkStatus': 'Preprint', 'description': description, 'abstract': abstract,
        'identifier': {'@type': 'PropertyValue', 'propertyID': 'DOI', 'value': doi},
        'keywords': subjects, 'isAccessibleForFree': True,
        'license': 'https://creativecommons.org/licenses/by/4.0/',
        'encoding': {'@type': 'MediaObject', 'contentUrl': pdf_url, 'encodingFormat': 'application/pdf'}
    })
    tags = {
        'title': paper_title, 'author': author, 'publication_date': issued.replace('-', '/'),
        'doi': doi, 'pdf_url': pdf_url, 'abstract_html_url': paper_url, 'language': 'en'
    }
    meta = '\n'.join(f'<meta name="citation_{name}" content="{escape(value)}">' for name, value in tags.items())
    head = f'''{meta}
<link rel="alternate" type="application/pdf" href="{pdf_url}">
<link rel="alternate" type="application/x-bibtex" href="{base}paper.bib">
<link rel="alternate" type="application/x-research-info-systems" href="{base}paper.ris">
{record}'''
    body = f'''<article id="preprint" class="reading preprint">
<div class="kicker">Mathematical optics &nbsp; / &nbsp; Preprint</div>
<h1 class="citation_title">{escape(paper_title)}</h1>
<p class="citation_author">{author}</p>
<div class="publine"><time datetime="{issued}">15 December 2026</time><span>Candidate solution · Not peer reviewed</span></div>
<div class="paperlinks"><a class="button main" href="photonic-bandgap.pdf">Read the paper <span>PDF · 28 pages</span></a>
<a href="{doi_url}">DOI {doi}</a></div>
<h2 id="abstract">Abstract</h2>
<p>{escape(abstract)}</p>
<p class="plain"><a href="./">Read the plain-language article <span aria-hidden="true">→</span></a></p>
<section id="cite" aria-labelledby="cite-heading">
<h2 id="cite-heading">Cite this preprint</h2>
<p>{escape(paper_citation)} <a href="{doi_url}">{doi_url}</a></p>
<div class="copyrow"><button class="copy" data-paper="true" data-text="{escape(paper_citation)}">Copy citation</button>
<a href="paper.bib" download>BibTeX</a><a href="paper.ris" download>RIS</a>
<span role="status" id="copied"></span></div></section>
<h2>Supporting materials</h2>
<ul><li><a href="photonic-bandgap.tex">LaTeX source</a> with figures and references</li>
<li><a href="verification/README.md">Numerical tests</a> of the effective operator</li>
<li><a href="lean/Proof-map.md">Lean proof map</a> with verified and open steps</li></ul>
<p class="credit">John Wyrwas posed the question, directed the project and takes responsibility for the manuscript. Astra 6.3 (GPT-6.3 Astra, OpenAI) developed the scientific and mathematical argument. Claude Opus 5.5 (Anthropic) provided AI critique. OpenAI Codex assisted with revisions, numerical checks and the Lean companion. The manuscript has not had independent human peer review.</p>
</article>'''
    (root/'paper.html').write_text(wrap(body, paper_head=head, paper_description=description), encoding='utf-8')
    (root/'paper.bib').write_text(bib + '\n', encoding='utf-8')
    ris = ['TY  - UNPB', 'AU  - Wyrwas, John', 'TI  - ' + paper_title,
           'PY  - ' + issued[:4], 'DA  - ' + issued.replace('-', '/'), 'PB  - Zenodo',
           'DO  - ' + doi, 'UR  - ' + doi_url, 'L1  - ' + pdf_url, 'AB  - ' + abstract,
           *['KW  - ' + term for term in subjects],
           'N1  - ' + re.search(r'note\s*=\s*\{([^}]+)\}', bib).group(1), 'ER  - ']
    (root/'paper.ris').write_bytes(('\r\n'.join(ris) + '\r\n').encode('utf-8'))

def convert(part):
    html = subprocess.check_output(
        ["pandoc", "-f", "gfm", "-t", "html", "--wrap=none"], input=part, text=True
    )
    return html.replace('href="CHALLENGE.md"', 'href="challenge.html"').replace(
        'href="blog.md"', 'href="index.html"').replace('10⁶³', '10<sup>63</sup>')

def wrap(body, board=False, *, paper_head=None, paper_description=None):
    heading = label if board else title
    description = ("Compare specific designs at a refractive-index ratio of 1.50. Share a stronger bound, a Lean proof or a reproducible correction." if board else
        "How similar can two transparent materials be and still block a band of light in every direction? In one proposed proof, a single repeat of the pattern would dwarf the observable universe.")
    nav = ('<a href="index.html">Read the note</a><a href="#share-an-entry">Enter</a>' if board else
        '<a href="#how-big-is-one-repeat">Try it</a><a href="challenge.html">Challenge</a><a href="#cite">Cite</a>')
    url = base + ('challenge.html' if board else '')
    extra = ''
    if paper_head:
        heading, description, url, extra = paper_title, paper_description, paper_url, paper_head
        nav = '<a href="./">Read the note</a><a href="#cite">Cite</a><a href="challenge.html">Challenge</a>'
    else:
        nav = '<a href="paper.html">Preprint</a>' + nav
        if not board:
            extra = structured({
                '@type': 'BlogPosting', 'headline': heading, 'url': base, 'datePublished': issued,
                'author': {'@type': 'Person', 'name': author}, 'description': description,
                'citation': {'@type': 'ScholarlyArticle', '@id': paper_url + '#preprint',
                             'name': paper_title, 'url': paper_url, 'sameAs': doi_url}
            })
    page_title = heading if paper_head else heading + ' · The Artificial Postdoc'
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
<link rel="icon" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 48 48'%3E%3Crect width='48' height='48' rx='10' fill='%23233b93'/%3E%3Cpath d='M5 24Q14 1 24 24T43 24' fill='none' stroke='white' stroke-width='4'/%3E%3Ccircle cx='24' cy='24' r='5' fill='%23f56128'/%3E%3C/svg%3E">
<link rel="canonical" href="{url}">
<meta property="og:url" content="{url}">
<title>{escape(page_title)}</title>
{extra}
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

write_paper_page()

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
