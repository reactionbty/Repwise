const CACHE_NAME="repwise-shell-v5";
const APP_SHELL=["./","./index.html","./manifest.webmanifest","./icon.svg","./icon-192.png","./icon-512.png"];
self.addEventListener("install",event=>event.waitUntil((async()=>{const cache=await caches.open(CACHE_NAME);await cache.addAll(APP_SHELL);await self.skipWaiting()})()));
self.addEventListener("activate",event=>event.waitUntil((async()=>{await Promise.all((await caches.keys()).filter(k=>k.startsWith("repwise-shell-")&&k!==CACHE_NAME).map(k=>caches.delete(k)));await self.clients.claim()})()));
self.addEventListener("fetch",event=>{
 const req=event.request,url=new URL(req.url),scope=new URL(self.registration.scope);
 if(req.method!=="GET"||url.origin!==scope.origin||!url.pathname.startsWith(scope.pathname))return;
 const navigation=req.mode==="navigate";
 if(!navigation&&!APP_SHELL.some(p=>new URL(p,scope).pathname===url.pathname))return;
 event.respondWith((async()=>{
  const cache=await caches.open(CACHE_NAME);
  if(navigation||url.pathname.endsWith("/index.html")){
   try{const res=await fetch(req,{cache:"no-store"});if(res.ok){try{await cache.put(req,res.clone());await cache.put(new URL("index.html",scope),res.clone())}catch{}return res}if(res.status<500)return res}catch{}
   return await cache.match(req)||await cache.match(new URL("index.html",scope))||new Response("Repwise is unavailable offline. Reconnect to load the app.",{status:503,headers:{"Content-Type":"text/plain; charset=utf-8"}});
  }
  const cached=await cache.match(req);if(cached)return cached;
  try{const res=await fetch(req);if(res.ok){try{await cache.put(req,res.clone())}catch{}}return res}catch{return new Response("",{status:503})}
 })());
});