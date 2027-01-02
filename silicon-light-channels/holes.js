'use strict';
const diameter = document.getElementById('diameter');
const sizes = document.querySelectorAll('button[data-d]');
const holes = document.querySelectorAll('#array circle');
function drill(nm) {
  const fraction = 1 - Math.PI * (nm / 2000) ** 2 / (Math.sqrt(3) / 2);
  diameter.value = nm;
  diameter.setAttribute('aria-valuetext', nm + ' nanometers');
  for (const circle of holes) circle.setAttribute('r', 98 * nm / 2000);
  for (const btn of sizes) btn.setAttribute('aria-pressed', String(Number(btn.dataset.d) === nm));
  document.getElementById('nm').textContent = nm + ' nm';
  document.getElementById('silicon').textContent = (100 * fraction).toFixed(1) + '%';
  // Theorem 2 uses the first smooth frequency window. Test the unrounded share.
  document.getElementById('conclusion').textContent = fraction <= 0.57435
    ? 'Over this band, solid silicon wins for every orientation of the plane.'
    : 'Over this band, solid silicon wins on average. The proof leaves individual orientations open.';
}
diameter.addEventListener('input', () => drill(Number(diameter.value)));
for (const btn of sizes) btn.addEventListener('click', () => drill(Number(btn.dataset.d)));
drill(Number(diameter.value));
document.querySelector('.interactive').hidden = false;
document.body.classList.add('live');
