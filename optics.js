"use strict";
const byId = id => document.getElementById(id);
const slider = byId('size');
if(slider){
  const format = scaled => {
    const tenths = Math.floor(scaled/100000);
    return tenths > 0 ? (tenths/10).toFixed(1)+' µm' : '—';
  };
  function update(){
    const side = Number(slider.value)*50;
    const mm = (side/1000).toFixed(2);
    byId('side').textContent = mm+' mm';
    slider.setAttribute('aria-valuetext', mm+' millimeters');
    // Table 2. Units of 10^-6 micrometers so decimal rounding is downward.
    byId('tight').textContent = format(35889*side-6614000);
    byId('wide').textContent = format(17821*side-4094000);
  }
  slider.addEventListener('input',update);
  byId('reset').addEventListener('click',()=>{ slider.value='20';update(); });
  update();
  document.querySelector('.interactive').hidden = false;
  document.body.classList.add('live');
  const choices = {
    F: [document.querySelector('.glyph').getAttribute('d'), 'The upright stroke changes sides.'],
    R: ['M26 22H71C115 22 122 67 92 79L115 114H90L68 82H47V114H26Z M47 40V64H72C92 64 92 40 72 40Z','The leg of the R ends up on the left.'],
    S: ['M102 30C84 16 29 14 29 48C29 80 87 71 87 89C87 101 56 103 36 86L24 102C47 122 109 123 109 88C109 52 51 62 51 46C51 35 77 34 92 46Z','A half turn would keep an ideal S looking the same.'],
    H: ['M23 22H45V58H91V22H113V114H91V78H45V114H23Z','The H looks the same after a left-to-right flip.']
  };
  const buttons = document.querySelectorAll('[data-letter]');
  const note = document.querySelector('.letter-note');
  note.hidden=false;
  document.querySelector('.letters').hidden=false;
  buttons.forEach(b => b.addEventListener('click',()=>{
    const letter=b.dataset.letter;
    buttons.forEach(q=>q.setAttribute('aria-pressed',String(q===b)));
    document.querySelectorAll('.glyph').forEach(p=>{
      p.setAttribute('fill-rule','evenodd');p.setAttribute('d',choices[letter][0]);
    });
    document.querySelector('.faces svg').setAttribute('aria-label','Letter '+letter+' on the front and its left-to-right reflection on the back.');
    note.textContent=choices[letter][1];
  }));
}
document.querySelectorAll('[data-copy]').forEach(button=>{
  button.hidden=false;
  button.addEventListener('click',async()=>{
    const element=byId(button.dataset.copy), note=document.querySelector('.copynote');
    try{
      await navigator.clipboard.writeText(element.textContent);
      note.textContent='Citation copied.';
    }catch(error){
      const selection=window.getSelection(),range=document.createRange();
      range.selectNodeContents(element);
      selection.removeAllRanges();selection.addRange(range);
      note.textContent='Citation selected. Use the Copy command on your device.';
    }
  });
});
