/* Stable bridge for Godot Web exports; loaded before engine startup. */
(()=>{
"use strict";
const state=window.gameTouch={x:0,y:0,fire:0,reset:0,aimX:0,aimY:0,aiming:false};
const held=new Map(),keys=new Map(),physical=new Set();
let canvas=null,profile=null,aimId=null;
function keyEvent(code,down){
 if(!canvas)return;
 const key=code.startsWith("Key")?code.slice(3).toLowerCase():code.startsWith("Digit")?code.slice(5):code;
 canvas.dispatchEvent(new KeyboardEvent(down?"keydown":"keyup",{code,key,bubbles:true,cancelable:true,repeat:false}));
}
function pressKey(code){
 let k=keys.get(code);
 if(k){clearTimeout(k.timer);k.count++;return}
 k={count:1,start:performance.now(),timer:null};keys.set(code,k);
 if(!physical.has(code))keyEvent(code,true);
}
function releaseKey(code,immediate=false){
 const k=keys.get(code);if(!k)return;
 if(!immediate&&--k.count>0)return;
 clearTimeout(k.timer);
 const finish=()=>{keys.delete(code);if(!physical.has(code))keyEvent(code,false)};
 const delay=immediate?0:Math.max(0,120-(performance.now()-k.start));
 if(delay)k.timer=setTimeout(finish,delay);else finish();
}
function sync(){
 const dirs=[...held.values()].filter(a=>a.kind==="move").map(a=>a.value);
 state.x=Number(dirs.includes("right"))-Number(dirs.includes("left"));
 state.y=Number(dirs.includes("down"))-Number(dirs.includes("up"));
}
function press(id,a){
 if(held.has(id)||!canvas||!profile||document.getElementById("status"))return false;
 held.set(id,a);
 canvas.focus({preventScroll:true});
 if(a.kind==="key")pressKey(a.value);
 else if(a.kind==="counter")state[a.value]++;
 sync();return true;
}
function release(id){
 const a=held.get(id);if(a){held.delete(id);if(a.kind==="key")releaseKey(a.value);sync()}
 if(aimId===id)aimId=null;
}
function clear(){
 held.clear();for(const code of [...keys.keys()])releaseKey(code,true);
 physical.clear();sync();aimId=null;state.aiming=false;
}
function aim(e){
 const r=canvas.getBoundingClientRect();if(!r.width||!r.height)return;
 state.aimX=Math.max(0,Math.min(1,(e.clientX-r.left)/r.width));
 state.aimY=Math.max(0,Math.min(1,(e.clientY-r.top)/r.height));state.aiming=true;
}
function attach(c,p){
 if(canvas)throw Error("Input adapter already attached");
 canvas=c;profile=p;
 canvas.addEventListener("keydown",e=>{if(e.isTrusted)physical.add(e.code)},true);
 canvas.addEventListener("keyup",e=>{if(e.isTrusted){physical.delete(e.code);if(keys.get(e.code)?.count>0)queueMicrotask(()=>keyEvent(e.code,true))}},true);
 if(p.aim){
  canvas.style.touchAction="none";
  canvas.addEventListener("pointerdown",e=>{if(e.pointerType==="touch"){if(aimId===null){aimId=e.pointerId;try{canvas.setPointerCapture(e.pointerId)}catch{}aim(e)}e.preventDefault();e.stopImmediatePropagation()}},true);
  canvas.addEventListener("pointermove",e=>{if(e.pointerType==="touch"){if(e.pointerId===aimId)aim(e);e.preventDefault();e.stopImmediatePropagation()}else if(e.pointerType==="mouse")state.aiming=false},true);
  for(const n of ["pointerup","pointercancel","lostpointercapture"])canvas.addEventListener(n,e=>{if(e.pointerType==="touch"){release(e.pointerId);e.preventDefault();e.stopImmediatePropagation()}},true);
  for(const n of ["touchstart","touchmove","touchend","touchcancel"])canvas.addEventListener(n,e=>{e.preventDefault();e.stopImmediatePropagation()},{capture:true,passive:false});
 }
}
window.addEventListener("blur",clear);window.addEventListener("pagehide",clear);
document.addEventListener("visibilitychange",()=>{if(document.hidden)clear()});
window.WebInputAdapter=Object.freeze({attach,press,release,clear});
})();
