'use strict';
const byId=id=>document.getElementById(id);
const control=byId('beams');
function formatHz(hz){
  for(const [size,label] of [[1e12,'THz'],[1e9,'GHz'],[1e6,'MHz'],[1e3,'kHz'],[1,'Hz'],[1e-3,'mHz'],[1e-6,'µHz']]){
    if(hz<size) continue;
    const value=hz/size, digits=2-Math.floor(Math.log10(value));
    const scale=10**digits;
    return (Math.ceil(value*scale)/scale).toFixed(Math.max(digits,0))+' '+label;
  }
}
function update(k){
  control.value=k;
  k=+control.value;
  byId('less').disabled=k===+control.min;
  byId('more').disabled=k===+control.max;
  byId('measure').textContent=k+' beams';
  control.setAttribute('aria-valuetext',k+' beams');
  const R=k/3.2, fraction=42000/(0.9*R)*Math.exp(-(R**1.5)/(16*Math.sqrt(12)));
  byId('bound').textContent=fraction>=1?'The whole octave':formatHz(299792458/(2*1.55e-6)*fraction);
  byId('note').textContent=fraction>=1?'The formula gives no useful limit here.':'90% of the power in every mixture';
}
control.addEventListener('input',()=>update(control.value));
byId('reset').addEventListener('click',()=>update(512));
byId('more').addEventListener('click',()=>update(+control.value+32));
byId('less').addEventListener('click',()=>update(+control.value-32));
update(512);

const copy=document.getElementById('copy');
if(copy) {
  copy.hidden=false;
  copy.addEventListener('click',async()=>{
    const source=document.getElementById('citation').innerText;
    const message=document.getElementById('copied');
    try{await navigator.clipboard.writeText(source); message.textContent='Copied';}
    catch {
      const field=document.createElement('textarea');
      field.setAttribute('aria-label','Citation to copy');
      field.value=source;
      message.replaceChildren(field);
      field.focus();
      field.select();
    }
  });
}

// Equal pulses at +45° and −45° to the vertical. Each vertical
// component has half the length of the sum when both point up.
const polarizer = byId('polarizer');
function sendPulses(input) {
  const a = input === 'b' ? 0 : 1;
  const b = input === 'a' ? 0 : input === 'subtract' ? -1 : 1;
  const fraction = (a + b) ** 2 / (2 * (a ** 2 + b ** 2));
  byId('field-a').style.display = a ? '' : 'none';
  byId('field-b').style.display = b ? '' : 'none';
  byId('field-b').setAttribute('transform', b < 0 ? 'rotate(180)' : 'rotate(0)');
  byId('passed-field').setAttribute('transform', 'rotate(-90) scale(' + (a + b) / 2 + ' 1)');
  byId('passed-field').style.display = a + b ? '' : 'none';
  byId('share').textContent = (100 * fraction) + '% of the energy gets through.';
  for (const button of polarizer.querySelectorAll('button')) {
    button.setAttribute('aria-pressed', String(button.dataset.input === input));
  }
}
for (const button of polarizer.querySelectorAll('button')) {
  button.addEventListener('click', () => sendPulses(button.dataset.input));
}
sendPulses('subtract');
polarizer.hidden = false;
