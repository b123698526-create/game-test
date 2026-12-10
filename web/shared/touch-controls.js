/* Presentation and per-entry profile loader; no game logic. */
(()=>{
"use strict";
const script=document.currentScript,profileUrl=script.dataset.profile,home=script.dataset.home;
const start=async()=>{
 const response=await fetch(profileUrl,{cache:"no-cache"});if(!response.ok)throw Error("Input profile HTTP "+response.status);
 const p=await response.json(),c=document.querySelector("canvas");
 if(!c||!Array.isArray(p.controls))throw Error("Invalid input profile");
 const adapter=window.WebInputAdapter;adapter.attach(c,p);
 const root=document.createElement("div");root.id="touch-controls";root.dataset.profile=p.id;
 const pad=document.createElement("div");pad.className="touch-pad";
 const actions=document.createElement("div");actions.className="touch-actions";
 const toggle=document.createElement("button");toggle.type="button";toggle.id="touch-toggle";toggle.textContent="觸控";toggle.setAttribute("aria-pressed","false");
 const homeLink=document.createElement("a");homeLink.href=home;homeLink.textContent="首頁";homeLink.id="hub-home";
 const nav=document.createElement("div");nav.className="touch-nav";nav.append(toggle,homeLink);
 for(const a of p.controls){
  const b=document.createElement("button");b.type="button";b.textContent=a.label;b.dataset.control=a.id;b.setAttribute("aria-label",a.name);b.className=a.group==="direction"?"direction "+a.id:"action";
  b.addEventListener("pointerdown",e=>{e.preventDefault();e.stopPropagation();if(adapter.press(e.pointerId,a)){try{b.setPointerCapture(e.pointerId)}catch{}b.classList.add("held")}});
  for(const n of ["pointerup","pointercancel","lostpointercapture"])b.addEventListener(n,e=>{adapter.release(e.pointerId);b.classList.remove("held");e.preventDefault()});
  b.addEventListener("contextmenu",e=>e.preventDefault());
  (a.group==="direction"?pad:actions).append(b);
 }
 const clear=()=>{adapter.clear();for(const b of root.querySelectorAll(".held"))b.classList.remove("held")};
 window.addEventListener("blur",clear);window.addEventListener("pagehide",clear);document.addEventListener("visibilitychange",()=>{if(document.hidden)clear()});
 function show(on){root.dataset.visible=String(on);toggle.setAttribute("aria-pressed",String(on));if(!on)clear()}
 toggle.onclick=()=>show(root.dataset.visible!=="true");
 root.append(pad,actions,nav);document.body.append(root);
 show(matchMedia("(any-pointer: coarse)").matches||navigator.maxTouchPoints>0);
 root.dataset.ready="true";
};
function boot(){start().catch(e=>{console.error("Web input adapter:",e);const a=document.createElement("a");a.id="hub-home";a.href=home;a.textContent="首頁";document.body.append(a)})}
if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",boot,{once:true});else boot();
})();
