"use strict";
const one = id => document.getElementById(id);
const contrast = one("contrast");
if (contrast) {
  const update = () => {
    const n = 10 ** Number(contrast.value);
    const delta = 1 / n;
    const rho = 1 + delta;
    const waves = (Math.cbrt(1 + 2*rho/delta) - 1) / (4*rho);
    one("parts").textContent = "1 part in " + n.toLocaleString("en-US");
    contrast.setAttribute("aria-valuetext", one("parts").textContent);
    one("waves").textContent = waves.toFixed(2);
    one("length").textContent = (waves/2).toFixed(2);
  };
  contrast.addEventListener("input", update);
  one("reset").addEventListener("click", () => { contrast.value = "6"; update(); });
  update();
}
const site = "https://blueeyedtomato.github.io/the-artificial-postdoc/photonic-bandgap/";
const published = location.href.startsWith(site);
if (published) {
  // Open Markdown and Lean source files in the GitHub viewer on the live site.
  for (const a of document.querySelectorAll('a[href$=".md"], a[href$=".lean"]')) {
    const path = a.getAttribute("href");
    if (/^(lean\/|verification\/|sources\.md)/.test(path))
      a.href = "https://github.com/blueeyedtomato/the-artificial-postdoc/blob/main/photonic-bandgap/" + path;
  }
}
function textFor(button) {
  let text = button.dataset.text;
  if (button.dataset.paper) {
    const doi = one("cite").querySelector('a[href^="https://doi.org/"]');
    return text + "\n" + doi.href;
  }
  if (button.dataset.quote) {
    const quote = document.querySelector("blockquote p").textContent;
    text = "“" + quote + "”\n— John Wyrwas, The Artificial Postdoc (candidate argument, not peer reviewed)";
  }
  if (button.dataset.entry) {
    text = ["Photonic bandgap challenge — [short result]", "Contributors and credit links", "Track and claim",
      "Material ratio, geometry and smallest feature, or proof statement",
      "Band edges, gap percentage, numerical checks or proof of certification",
      "Code, data, run instructions or precise correction", "Prior work and comparison",
      "Independent reproduction status", "Challenge proposed by John Wyrwas, The Artificial Postdoc (2026)"].join("\n");
  }
  return text + (published ? "\n" + site : "");
}
for (const button of document.querySelectorAll("button.copy")) {
  button.addEventListener("click", async () => {
    const text = textFor(button);
    try {
      await navigator.clipboard.writeText(text);
      one("copied").textContent = "Copied";
    } catch {
      const box = document.createElement("textarea");
      box.setAttribute("aria-label", "Select and copy this text");
      box.readOnly = true;
      box.value = text;
      one("copied").replaceChildren(box);
      box.focus();
      box.select();
    }
  });
}
