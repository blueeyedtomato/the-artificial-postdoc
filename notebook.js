"use strict";
const byId = id => document.getElementById(id);
const bias = byId("bias");
const showOdd = byId("show");
const deg = 180 / Math.PI;
const fitAngle = deg * Math.atan((1 - Math.sin(1)) / (Math.cos(1) - 1));

// Ideal difference signal with the no-signal offset removed and slope set to 1.
function response(x, degrees) {
  const delta = degrees / deg;
  return (Math.sin(x + delta) - Math.sin(delta)) / Math.cos(delta);
}
function trace(evaluate) {
  const points = [];
  for (let i = -100; i <= 100; i++) {
    const x = i / 100;
    const y = evaluate(x);
    points.push((i === -100 ? "M" : "L") +
      (289 + x * 211).toFixed(2) + " " + (161 - y * 100).toFixed(2));
  }
  return points.join(" ");
}
function signed(value, digits = 4) {
  const sign = value < 0 ? "−" : value > 0 ? "+" : "";
  return sign + Math.abs(value).toFixed(digits);
}
function render() {
  const a = Number(bias.value);
  const left = response(-1, a);
  const right = response(1, a);
  const odd = (right - left) / 2;
  const angle = signed(a, Number.isInteger(a) ? 0 : 2) + "°";
  byId("angle").textContent = angle;
  bias.setAttribute("aria-valuetext", angle);
  bias.style.setProperty("--pct", (a + 45) * 100 / 90 + "%");
  byId("curve").setAttribute("d", trace(x => response(x, a)));
  byId("oddCurve").setAttribute("d", showOdd.checked ?
    trace(x => (response(x, a) - response(-x, a)) / 2) : "");
  byId("oddKey").hidden = !showOdd.checked;
  byId("leftPoint").setAttribute("cy", 161 - left * 100);
  byId("rightPoint").setAttribute("cy", 161 - right * 100);
  byId("negative").textContent = signed(left);
  byId("positive").textContent = signed(right);
  byId("oddVal").textContent = signed(odd);
  let caption;
  if (Math.abs(a - fitAngle) < 0.001) {
    caption = "A perfect hit on the right. On the left, the magnitude is 31.71% too small.";
  } else if (Math.abs(a) < 0.001) {
    caption = "Both ends miss by 15.85%. At quadrature the whole response is odd.";
  } else {
    const closer = a > 0 ? "left" : "right";
    caption = "At " + angle + ", the " + closer + " endpoint is closer to its target. Half the difference is still " + odd.toFixed(4) + ".";
  }
  if (showOdd.checked) caption += " The dotted curve is the odd part.";
  byId("result").textContent = caption;
}
function setBias(a) {
  bias.value = String(a);
  render();
}
bias.addEventListener("input", render);
showOdd.addEventListener("change", render);
byId("fit").addEventListener("click", () => setBias(fitAngle));
byId("zero").addEventListener("click", () => setBias(0));
byId("copy").addEventListener("click", async event => {
  const button = event.currentTarget;
  try {
    await navigator.clipboard.writeText(byId("script").textContent);
    button.textContent = "Copied";
    setTimeout(() => { button.textContent = "Copy code"; }, 2200);
  } catch {
    byId("source").open = true;
    const range = document.createRange();
    range.selectNodeContents(byId("script"));
    const selection = window.getSelection();
    selection.removeAllRanges();
    selection.addRange(range);
    button.textContent = "Selected for copying";
    byId("script").scrollIntoView({block: "center"});
  }
});
render();
