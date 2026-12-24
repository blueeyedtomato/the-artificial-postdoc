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
