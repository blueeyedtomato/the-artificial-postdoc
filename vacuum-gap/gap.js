"use strict";
(() => {
  const demo = document.querySelector('.gap-demo');
  const slider = demo.querySelector('#gap');
  const plot = demo.querySelector('.gap-points');
  const temperature = 300;
  const kB = 1.380649e-23;
  const hbar = 6.62607015e-34 / (2 * Math.PI);
  const sigma = 5.670374419e-8;
  // From W/(m² K) to mW/K for one square millimeter.
  const scale = 1e-6 * 1000;
  const blackbody = 4 * sigma * temperature ** 3 * scale;
  // Table 1 already includes all waves. Each coefficient multiplies kB² T/(ℏ d²).
  const rows = [
    [10,   0.0904, 0.174],
    [30,   0.0905, 0.175],
    [100,  0.0908, 0.179],
    [300,  0.0931, 0.189],
    [1000, 0.1131, 0.228]
  ].map(([nm, layered, periodic]) => {
    const unit = kB ** 2 * temperature / (hbar * (nm * 1e-9) ** 2) * scale;
    return { nm, layered: layered * unit, periodic: periodic * unit };
  });

  const series = ['layered', 'periodic'];
  for (const row of rows) {
    const column = document.createElement('div');
    column.dataset.nm = row.nm.toLocaleString('en-US');
    for (const name of series) {
      const dot = document.createElement('i');
      dot.className = name;
      // The chart runs from 1× to just above 100,000×, in decades.
      dot.style.bottom = (Math.log10(row[name] / blackbody) * 18) + '%';
      column.append(dot);
    }
    plot.append(column);
  }

  function update() {
    const index = Number(slider.value);
    const row = rows[index];
    slider.setAttribute('aria-valuetext', row.nm + ' nanometers');
    demo.querySelector('#gap-width').textContent = row.nm.toLocaleString('en-US') + ' nm';
    for (const name of series) {
      const result = demo.querySelector('.values .' + name);
      const ratio = row[name] / blackbody;
      result.querySelector('output').textContent = row[name].toPrecision(3) + ' mW/K';
      result.querySelector('small').textContent =
        ratio.toLocaleString('en-US', {maximumFractionDigits: ratio < 100 ? 1 : 0}) + '× blackbody';
    }
    Array.from(plot.children).forEach((column, i) => column.classList.toggle('selected', i === index));
  }

  slider.addEventListener('input', update);
  demo.querySelector('button').addEventListener('click', () => {
    slider.value = slider.defaultValue;
    update();
  });
  update();
  demo.classList.add('live');
  demo.querySelector('.interactive').hidden = false;
})();

(() => {
  const figure = document.querySelector('#phase');
  const controls = figure.querySelector('.phase-controls');
  const angle = controls.querySelector('#angle');
  // Leave the static, optimal example in place for printing.
  const original = figure.querySelector('svg');
  const plot = original.cloneNode(true);
  plot.querySelectorAll('[id]').forEach(node => node.removeAttribute('id'));
  plot.classList.add('static-plot');
  figure.prepend(plot);

  function compare() {
    // Fixed phase integral. Width relative to the pi/2 reference is (pi/2)/phase.
    const degrees = Number(angle.value);
    const width = 90 / degrees;
    const power = Math.sin(degrees * Math.PI / 180) ** 2;
    const area = width * power;
    const percent = (100 * power).toFixed(1) + '% power';
    const bar = figure.querySelector('#band');
    bar.setAttribute('width', 106 * width);
    bar.setAttribute('height', 100 * power);
    bar.setAttribute('x', 362 - 53 * width);
    bar.setAttribute('y', 127 - 100 * power);
    const label = figure.querySelector('#area');
    label.setAttribute('y', 134 - 50 * power);
    label.textContent = area.toFixed(2);
    figure.querySelector('#width').textContent = width.toFixed(2) + '× width';
    figure.querySelector('#power').textContent = percent;
    figure.querySelector('#degrees').textContent = degrees.toFixed(1) + '°';
    const result = area <= 1 + 1e-10 ? 'Same area' : (100 * (area - 1)).toFixed(1) + '% more area';
    figure.querySelector('#gain').textContent = result;
    original.setAttribute('aria-label', 'Compared with perfect transmission, the second channel has ' +
      percent + ', ' + width.toFixed(2) + ' times the width. ' + result + '.');
    angle.setAttribute('aria-valuetext', degrees.toFixed(1) + ' degrees, ' + result);
  }
  angle.addEventListener('input', compare);
  controls.querySelector('button').addEventListener('click', () => {
    angle.value = angle.defaultValue;
    compare();
  });
  compare();
  controls.hidden = false;
})();
