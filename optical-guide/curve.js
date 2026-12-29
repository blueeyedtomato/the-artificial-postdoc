"use strict";
(() => {
  const demo = document.querySelector('#try.dispersion');
  const controls = demo.querySelector('.interactive');
  const slider = controls.querySelector('input');
  // Keep the original diagram for print, even after the reader moves the line.
  const diagram = demo.querySelector('.diagram').cloneNode(true);
  controls.prepend(diagram);
  const laser = diagram.querySelector('.laser');
  const [left, right, back, still] = laser.querySelectorAll('circle, .returning');

  // The SVG draws f(t) = t³ − 3t on [−2.2, 2.2]. Each of its three
  // monotone pieces has at most one intersection with the laser line.
  function crossing(f, a, b) {
    const increasing = b <= -1 || a >= 1;
    for (let i = 0; i < 30; i++) {
      const t = (a + b) / 2;
      if ((t*t*t - 3*t < f) === increasing) a = t;
      else b = t;
    }
    return 242 + 91 * (a + b) / 2;
  }

  function update() {
    const f = Number(slider.value) / 10;
    const turning = Math.abs(f) === 2;
    const three = Math.abs(f) < 2;
    const count = three ? 3 : turning ? 2 : 1;
    laser.setAttribute('transform', 'translate(0 ' + (89 - 18*f) + ')');

    left.setAttribute('visibility', f < 2 ? 'visible' : 'hidden');
    right.setAttribute('visibility', f > -2 ? 'visible' : 'hidden');
    back.setAttribute('visibility', three ? 'visible' : 'hidden');
    still.setAttribute('visibility', turning ? 'visible' : 'hidden');
    if (f < 2) left.setAttribute('cx', crossing(f, -2.2, -1));
    if (f > -2) right.setAttribute('cx', crossing(f, 1, 2.2));
    if (three) back.setAttribute('transform', 'translate(' + (crossing(f, -1, 1) - 242) + ' 0)');
    if (turning) still.setAttribute('cx', f > 0 ? 151 : 333);

    diagram.querySelector('strong').textContent = count === 1 ? '1 mode' : count + ' modes';
    diagram.querySelector('.forward').textContent = three ? '2 forward' : '1 forward';
    diagram.querySelector('.backward').hidden = !three;
    diagram.querySelector('.stationary').hidden = !turning;
    const state = three ? 'Two rising crossings and one falling crossing.'
      : turning ? 'One rising crossing and one point with zero slope.'
      : 'One rising crossing.';
    diagram.querySelector('svg').setAttribute('aria-label',
      'Frequency plotted against phase advance per millimeter. ' + state);
    slider.setAttribute('aria-valuetext', (Number(slider.value) + 30) + ' of 60 steps. ' + state);
  }

  slider.addEventListener('input', update);
  controls.querySelector('button').addEventListener('click', () => {
    slider.value = slider.defaultValue;
    update();
  });
  update();
  demo.classList.add('enhanced');
  controls.hidden = false;
})();
