(()=>{
const canvas=document.createElement('canvas');canvas.id='site-character-field';canvas.setAttribute('aria-hidden','true');document.body.prepend(canvas);const c=canvas.getContext('2d');
const ring=document.createElement('div'),dot=document.createElement('div');ring.className='site-cursor-ring';dot.className='site-cursor-dot';ring.setAttribute('aria-hidden','true');dot.setAttribute('aria-hidden','true');document.body.append(ring,dot);
const reduced=matchMedia('(prefers-reduced-motion: reduce)').matches,fine=matchMedia('(hover:hover) and (pointer:fine)');
const state={chars:'01',cursor:'ring',playing:!reduced,radius:80};
document.body.dataset.siteCursor=state.cursor;
let w=0,h=0,points=[],time=0,last=0,ringX=0,ringY=0,needsRects=true,docRects=[],rafId=null;
const pointer={x:-1000,y:-1000,vx:0,vy:0,active:false};
function measureDocRects(){
 const sy=window.scrollY||0,sx=window.scrollX||0;
 docRects=[...document.querySelectorAll('h1,h2,.hero-statement,.hero-role')].map(el=>{const r=el.getBoundingClientRect();return{left:r.left+sx,right:r.right+sx,top:r.top+sy,bottom:r.bottom+sy,width:r.width,height:r.height};}).filter(r=>r.width>0&&r.height>0);
 needsRects=false;
}
function resize(){w=innerWidth;h=innerHeight;const dpr=Math.min(devicePixelRatio||1,2);canvas.width=Math.round(w*dpr);canvas.height=Math.round(h*dpr);c.setTransform(dpr,0,0,dpr,0,0);points=[];for(let y=12;y<h;y+=23)for(let x=12;x<w;x+=21)points.push({bx:x,by:y,x,y,vx:0,vy:0,phase:Math.random()*Math.PI*2,char:Math.random()<.5?'0':'1',alpha:.3+Math.random()*.7,mint:Math.random()<.065,next:Math.random()*.26});needsRects=true;}
addEventListener('resize',resize,{passive:true});resize();
document.fonts?.ready?.then(()=>{needsRects=true;});
const observedMain=document.querySelector('main');
if(observedMain){
 new MutationObserver(mutations=>{
  for(let i=0;i<mutations.length;i++){
   const m=mutations[i];
   if(m.type==='childList'||(m.type==='attributes'&&m.target instanceof Element&&m.target.id.startsWith('view-'))){needsRects=true;break;}
  }
 }).observe(observedMain,{childList:true,subtree:true,attributes:true,attributeFilter:['class']});
}
addEventListener('pointermove',e=>{if(!fine.matches||e.pointerType==='touch')return;pointer.vx=pointer.active?e.clientX-pointer.x:0;pointer.vy=pointer.active?e.clientY-pointer.y:0;if(!pointer.active){ringX=e.clientX;ringY=e.clientY;}pointer.x=e.clientX;pointer.y=e.clientY;pointer.active=true;document.body.classList.toggle('matrix-cursor-active',state.cursor!=='system');},{passive:true});
function leave(){pointer.active=false;document.body.classList.remove('matrix-cursor-active');}document.documentElement.addEventListener('pointerleave',leave,{passive:true});addEventListener('blur',leave);
function frame(now){
 if(document.hidden){rafId=null;last=0;return;}
 rafId=requestAnimationFrame(frame);
 let dt=last?Math.min((now-last)/1000,.05):.016;last=now;
 let step=dt*60;if(state.playing)time+=dt;
 if(needsRects)measureDocRects();
 const sy=window.scrollY||0,sx=window.scrollX||0,activeRects=[];
 for(let i=0;i<docRects.length;i++){
  const r=docRects[i],top=r.top-sy,bottom=r.bottom-sy;
  if(bottom>0&&top<h)activeRects.push({left:r.left-sx,right:r.right-sx,top,bottom});
 }
 c.clearRect(0,0,w,h);c.font='12px ui-monospace,monospace';c.textAlign='center';c.textBaseline='middle';
 for(const p of points){
  let heat=0;
  if(state.playing){
   if(time>p.next){if(state.chars==='01')p.char=p.char==='0'?'1':'0';else{let next;do{next=state.chars[Math.floor(Math.random()*state.chars.length)]}while(next===p.char);p.char=next;}p.next=time+.08+Math.random()*.18;}
   p.vx+=(p.bx+Math.sin(time*.5+p.phase)*2-p.x)*.023*step;
   p.vy+=(p.by+Math.cos(time*.4+p.phase)*2-p.y)*.023*step;
   if(pointer.active&&!reduced){let dx=p.x-pointer.x,dy=p.y-pointer.y,d=Math.hypot(dx,dy);if(d<state.radius){let f=Math.pow(1-d/state.radius,2)*3.9;p.vx+=(dx/Math.max(d,1)*f+pointer.vx*.018)*step;p.vy+=(dy/Math.max(d,1)*f+pointer.vy*.018)*step;heat=1-d/state.radius;}}
   p.vx*=Math.pow(.88,step);p.vy*=Math.pow(.88,step);p.x+=p.vx*step;p.y+=p.vy*step;
  }
  let quiet=1;
  for(let i=0;i<activeRects.length;i++){const r=activeRects[i];if(p.x>r.left-12&&p.x<r.right+12&&p.y>r.top-8&&p.y<r.bottom+8){quiet=.2;break;}}
  const alpha=(.24*p.alpha+heat*.3)*quiet;
  c.fillStyle=(p.mint||heat>.25)?'rgba(110,231,183,'+alpha+')':'rgba(156,163,175,'+alpha+')';
  c.fillText(p.char,p.x,p.y);
 }
 ringX+=(pointer.x-ringX)*(reduced?1:1-Math.exp(-dt*18));ringY+=(pointer.y-ringY)*(reduced?1:1-Math.exp(-dt*18));
 ring.style.transform='translate3d('+(ringX-15)+'px,'+(ringY-15)+'px,0)';
 dot.style.transform='translate3d('+(pointer.x-2)+'px,'+(pointer.y-2)+'px,0)';
 pointer.vx*=.6;pointer.vy*=.6;
}
function syncLoop(){
 if(document.hidden){if(rafId!==null){cancelAnimationFrame(rafId);rafId=null;}last=0;}
 else if(rafId===null){last=0;rafId=requestAnimationFrame(frame);}
}
document.addEventListener('visibilitychange',syncLoop);
syncLoop();
})();
