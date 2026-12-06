const CACHE_NAME = "repwise-shell-v4";
const APP_SHELL = ["./", "./index.html", "./manifest.webmanifest", "./icon.svg", "./icon-192.png", "./icon-512.png"];
self.addEventListener("install", event => {
 event.waitUntil(caches.open(CACHE_NAME).then(cache => cache.addAll(APP_SHELL)));
 self.skipWaiting();
});
self.addEventListener("activate", event => {
 event.waitUntil((async()=>{
  const keys=await caches.keys();
  await Promise.all(keys.filter(key=>key.startsWith('repwise-shell-')&&key!==CACHE_NAME).map(key=>caches.delete(key)));
  await self.clients.claim();
 })());
});
self.addEventListener("fetch", event => {
 if(event.request.method!=="GET" || new URL(event.request.url).origin!==self.location.origin)return;
 const isPage=event.request.mode==="navigate" || new URL(event.request.url).pathname.endsWith("/index.html") || new URL(event.request.url).pathname.endsWith("/");
 if(isPage){
  event.respondWith((async()=>{
   try{
    const response=await fetch(event.request,{cache:"no-store"});
    if(response.ok){const cache=await caches.open(CACHE_NAME);cache.put(event.request,response.clone());}
    return response;
   }catch{return (await caches.match(event.request)) || caches.match("./index.html");}
  })());
  return;
 }
 event.respondWith((async()=>{
  const cached=await caches.match(event.request);if(cached)return cached;
  try{const response=await fetch(event.request);if(response.ok&&response.type==="basic")caches.open(CACHE_NAME).then(cache=>cache.put(event.request,response.clone()));return response;}
  catch{return Response.error();}
 })());
});
