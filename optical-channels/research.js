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
