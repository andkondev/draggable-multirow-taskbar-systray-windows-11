(() => {
'use strict';
const compare = document.querySelector('#compare');
const copy = compare.querySelector('.copy');
const initial = copy.innerHTML;
const samples = compare.querySelector('.samples');
const shortcuts = compare.querySelector('.shortcuts');
const strips = Array.from(compare.querySelectorAll('.strip'));
const crops = Array.from(samples.querySelectorAll('.crop'));
const topics = [
 ['Search','Start, Search & Task View',
 'Windows 11 shrinks Search to a magnifying glass here. The mod keeps the full box across both rows, with Start and Task View centered beside it.',0,0],
 ['Pins','Pinned apps',
 'Your pins keep their order and wrap onto the second row. Windows automatically uses larger icons when there’s room.',134,404],
 ['Windows','Windows & underlines',
 'Task Manager is active in both shots. Look below its icon to see the short marker expand into a line across the button.',404,886],
 ['Tray','System tray',
 'Network, sound and battery share the second row with app icons. Windows keeps the three controls in their usual order.',1253,1527],
 ['Clock','Clock & date',
 'The clock and date stay together at the right edge, centered across both rows.',1812,1812]
];
// Screenshot coordinates for each interactive region, in original pixels.
// Shortcuts and running apps alternate in the same pin order across rows.
const regions = [
 [[0,0,134],[1,134,214],[2,214,689],[1,689,929],[2,929,1024],[1,1024,1150],[2,1150,1253],[3,1253,1812],[4,1812,1920]],
 [[0,0,404],[1,404,514,0,50],[2,514,1406,0,50],[1,1406,1527,0,50],
  [1,404,624,50,50],[2,624,749,50,50],[1,749,969,50,50],[2,969,1527,50,50],[3,1527,1812],[4,1812,1920]]
];
let current=null;
const controls=[];
function select(id){
 if(current===id)return;
 current=id;
 for(const el of controls){
  const on=Number(el.dataset.zone)===id;
  el.toggleAttribute('data-active',on);
  el.setAttribute('aria-pressed',String(on));
 }
 samples.hidden=id===null;
 if(id===null){copy.innerHTML=initial;return}
 const [,title,summary,x1,x2]=topics[id];
 copy.querySelector('h3').textContent=title;
 copy.querySelector('p').textContent=summary;
 const widths=[[134,404],[80,110],[285,520],[559,285],[108,108]][id];
 const span=Math.max(374,...widths);
 crops.forEach((crop,i)=>{
  const width=widths[i];
  crop.style.width=(width/span*100)+'%';
  crop.style.aspectRatio=width+'/'+(i?120:60);
  const img=crop.firstChild;
  img.style.width=(1920/width*100)+'%';
  img.style.left=(-(i?x2:x1)/width*100)+'%';
 });
}
function button(parent,id,caption){
 const btn=document.createElement('button');
 btn.type='button';
 btn.dataset.zone=id;
 btn.setAttribute('aria-label',caption);
 btn.setAttribute('aria-pressed','false');
 btn.addEventListener('pointerenter',e=>{if(e.pointerType==='mouse')select(id)});
 btn.addEventListener('focus',()=>select(id));
 btn.addEventListener('click',()=>select(id));
 parent.append(btn);
 controls.push(btn);
 return btn;
}
strips.forEach((strip,i)=>{
 const img=strip.querySelector('img').cloneNode();
 img.alt='';
 crops[i].append(img);
 const seen=new Set();
 regions[i].forEach(([id,left,right,top=0,height=100])=>{
  const el=button(strip,id,(i?'Windows 11 with mod, ':'Original Windows 11, ')+topics[id][1]);
  Object.assign(el.style,{left:left/19.2+'%',width:(right-left)/19.2+'%',top:top+'%',height:height+'%'});
  if(seen.has(id)){el.tabIndex=-1;el.setAttribute('aria-hidden','true')}
  seen.add(id);
 });
});
topics.forEach(([short,label],id)=>{button(shortcuts,id,label).textContent=short});
compare.addEventListener('pointerleave',e=>{if(e.pointerType==='mouse')select(null)});
compare.addEventListener('focusout',e=>{if(!compare.contains(e.relatedTarget))select(null)});
document.addEventListener('keydown',e=>{if(e.key==='Escape')select(null)});
document.addEventListener('pointerdown',e=>{if(!compare.contains(e.target))select(null)});
})();
