"use strict";
const button = document.querySelector('button[data-paper]');
const statusLine = document.getElementById('copied');
button.hidden = false;
button.addEventListener('click', async () => {
  const citation = document.getElementById('citation').textContent.trim();
  try {
    await navigator.clipboard.writeText(citation);
    statusLine.textContent = 'Copied';
  } catch {
    const box = document.createElement('textarea');
    box.setAttribute('aria-label', 'Citation for manual copying');
    box.readOnly = true;
    box.value = citation;
    statusLine.replaceChildren('Select and copy the citation below.', box);
    box.focus();
    box.select();
  }
});
