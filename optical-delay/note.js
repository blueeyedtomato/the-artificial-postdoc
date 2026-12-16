"use strict";
(() => {
  const id = name => document.getElementById(name);
  const knob = id("period"), lap = id("lap");
  const period = 5;
  function gcd(x,y) { while (y) [x,y]=[y,x%y]; return x; }
  function dial(key,steps,n) {
    const hand = id("hand-"+key);
    const marks = id("marks-"+key);
    marks.replaceChildren();
    for (let i=0;i<steps;i++) {
      const el=document.createElementNS("http://www.w3.org/2000/svg","circle");
      el.setAttribute("cx",70); el.setAttribute("cy",14);
      el.setAttribute("transform","rotate("+(360*i/steps)+" 70 70)");
      el.setAttribute("r",i===0 ? 5 : 2.5);
      el.setAttribute("fill",i===0 ? "currentColor" : "#8b96b3");
      marks.appendChild(el);
    }
    const remainder=n%steps;
    hand.setAttribute("transform","rotate("+(360*remainder/steps)+" 70 70)");
    id("read-"+key).textContent=remainder===0 ? "Noon" : remainder+" of "+steps;
  }
  function show() {
    const q=Number(knob.value), end=q*period/gcd(q,period);
    lap.max=end;
    const n=Number(lap.value);
    id("q").textContent=q+" half-turns";
    id("q-label").textContent=q;
    id("lap-count").textContent=n+" / "+end;
    id("first").textContent=end;
    id("place").textContent=end%2 ? "Exit grating" : "Entrance";
    knob.setAttribute("aria-valuetext",q+" half-turns per repeat");
    lap.setAttribute("aria-valuetext","Half-turn "+n+" of "+end);
    dial("a",period,n);
    dial("b",q,n);
    const timing=n===0 ? "Both hands start at noon." :
      n===end ? "Both hands are back at noon for the first time." :
      n%period===0 ? "Only the width pattern has returned." :
      n%q===0 ? "Only the height pattern has returned." :
      "Neither pattern has returned.";
    const side=n%2 ? "exit" : "entrance";
    id("result").textContent=timing+" The light is at the "+side+" grating.";
    id("next").disabled=n===end;
    id("return").disabled=n===end;
  }
  function setPeriod(value) {
    knob.value=String(value);
    lap.value=0;
    show();
  }
  const extra = id("two-clocks-one-exit");
  function openExample() {
    if (location.hash === "#" + extra.id) extra.open = true;
  }
  window.addEventListener("hashchange", openExample);
  openExample();
  document.querySelector('nav a[href="#two-clocks-one-exit"]').addEventListener("click", () => {
    extra.open=true;
  });
  if(lap && knob) {
    knob.addEventListener("input",() => setPeriod(knob.value));
    lap.addEventListener("input",show);
    id("next").addEventListener("click",()=>{lap.stepUp(); show()});
    id("return").addEventListener("click",()=>{lap.value=lap.max; show()});
    id("reset").addEventListener("click",()=>{setPeriod(7);lap.value=5;show()});
    id("demo").hidden=false;
    show();
  }
  for (const el of document.querySelectorAll("[data-copy]")) {
    el.hidden=false;
    el.addEventListener("click",async () => {
      const citation=id("citation").textContent.trim();
      const value=el.dataset.copy==="quote" ?
        "“"+document.querySelector("blockquote").textContent.trim()+"”\n— "+citation : citation;
      const state=id("copied");
      try {
        await navigator.clipboard.writeText(value);
        state.textContent=el.dataset.copy==="quote" ? "Quote and credit copied." : "Citation copied.";
      } catch {
        const box=document.createElement("textarea");
        box.setAttribute("aria-label","Select and copy this text");
        box.value=value; box.readOnly=true; box.rows=5;
        state.replaceChildren("Copy the selected text.",box);
        box.focus(); box.select();
      }
    });
  }
})();
