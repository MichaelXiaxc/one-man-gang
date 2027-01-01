const $ = id => document.getElementById(id)
const film = $("film"), seek = $("seek"), screenBox = $("screen")
const pad = n => String(n).padStart(2,"0")
const clamp = (x, lo, hi) => Math.max(lo,Math.min(x,hi))
function clock(seconds, precise=true) {
 const tenths=Math.max(0,Math.round(seconds*10))
 const whole=precise?Math.floor(tenths/10):Math.round(seconds)
 return pad(Math.floor(whole/60))+":"+pad(whole%60)+(precise?"."+(tenths%10):"")
}
function part(tag,cls,text) {
 const node=document.createElement(tag)
 if(cls)node.className=cls
 if(text!==undefined)node.textContent=text
 return node
}
function icon(button,name,label) {
 button.querySelector("use").setAttribute("href","#i-"+name)
 if(label)button.setAttribute("aria-label",label)
}
function setCurrent(node, yes) { node.setAttribute("aria-current",String(yes)) }
function setPressed(node, yes) { node.setAttribute("aria-pressed",String(yes)) }
function button(cls,label) {
 const b=part("button",cls)
 b.type="button"
 b.setAttribute("aria-label",label)
 return b
}
function portrait(index) {
 const image=part("img")
 image.src=MASKS[index%MASKS.length]
 image.alt=""
 image.draggable=false
 image.width=image.height=168
 return image
}
function preferred(c,key) {
 return c.cuts[key] ? key : Object.keys(c.cuts)[0]
}
let current, variant, clip, take=-1, shown=[], movieKey="", loopAt=-1, raf=0, rate=1, drawn=-1
const frameNow=()=>Math.max(0,Math.floor(film.currentTime*clip.fps+.0001))
const stamp=f=>clock(f/clip.fps)
const casesList=$("cases"), takeList=$("takes"), volume=$("volume"), search=$("search")
const links = new Map(), sections = new Map()
volume.append(new Option("全部片目",""))
for(const [id,name] of new Map(CASES.map(c=>[c.group,c.chapter]))) {
 volume.append(new Option("第 "+id+" 卷　"+name,String(id)))
}
for(const c of CASES) {
 if(!sections.has(c.group)){
  const heading=part("div","series")
  heading.append(part("span","","第 "+pad(c.group)+" 卷"),part("strong","",c.chapter))
  casesList.append(heading)
  sections.set(c.group,heading)
 }
 const entry=button("entry",pad(c.id)+" "+c.name)
 entry.dataset.id=c.id
 entry.title=c.chapter+"　·　"+c.object
 entry.append(part("b","",pad(c.id)),part("span","name",c.name),part("time"))
 entry.addEventListener("click",()=>select(c,variant,0,true))
 casesList.append(entry)
 links.set(c,entry)
}
function revealEntry() {
 const b=links.get(current)
 if(!b || b.hidden)return
 const outer=casesList.getBoundingClientRect(), item=b.getBoundingClientRect()
 if(item.bottom>outer.bottom)casesList.scrollTop+=item.bottom-outer.bottom+3
 else if(item.top<outer.top)casesList.scrollTop-=outer.top-item.top+3
}
function catalog() {
 const q=search.value.trim().toLowerCase()
 shown=CASES.filter(c=>{
  const ok=(!volume.value || volume.value===String(c.group)) &&
   (!q || [pad(c.id),c.name,c.object,c.chapter].some(x=>x.toLowerCase().includes(q)))
  const b=links.get(c)
  const v=c.cuts[preferred(c,variant)]
  b.querySelector("time").textContent=clock(v.frames/v.fps,false)
  b.hidden=!ok
  setCurrent(b,c===current)
  return ok
 })
 $("counter").textContent=pad(shown.length)+" 案"
 $("counter").hidden=!!volume.value
 $("volume-name").textContent=volume.selectedOptions[0].text
 for(const [group,heading] of sections)heading.hidden=!!q||!!volume.value||!shown.some(c=>c.group===group)
 $("empty").hidden=shown.length>0
 revealEntry()
}
function searching(yes) {
 $("searchbox").hidden=!yes
 $("find").setAttribute("aria-expanded",String(yes))
 $("find").tabIndex=yes?-1:0
 volume.tabIndex=yes?-1:0
 if(yes){
  volume.value=""
  search.focus()
  search.select()
 } else {
  search.value=""
  $("find").focus({preventScroll:true})
 }
 catalog()
}
$("find").onclick=()=>searching(true)
$("dismiss").onclick=()=>searching(false)
search.oninput=catalog
search.onkeydown=e=>{
 if(e.key==="Escape")searching(false)
 if(e.key==="Enter" && shown.length){
  const chosen=shown[0]
  searching(false)
  select(chosen,variant,0,true)
 }
}
volume.onchange=()=>{casesList.scrollTop=0;catalog()}

function describe() {
 $("serial").textContent=pad(current.id)
 $("title").textContent=current.name
 $("object").textContent=current.object
 $("number").textContent="Nº "+pad(current.id)+variant
 $("single").href=clip.movie
 $("single").setAttribute("aria-label",current.name+" · "+clip.name+"单片")
 $("single").title="打开 MP4　"+current.name+" · "+clip.name
 $("note").textContent=clip.note
 $("facts").replaceChildren(...clip.facts.map(([what,value])=>{
  const row=part("div")
  row.append(part("span","",what),part("b","",value))
  return row
 }))
 $("memo").hidden=!clip.note&&!clip.facts.length
 $("cuts").replaceChildren(...Object.entries(current.cuts).map(([v,item])=>{
  const n=item.rounds.length
  const b=button("cut",item.name+" · "+n+" 轮")
  b.dataset.cut=v
  b.title=item.name+"　"+clock(item.frames/item.fps,false)+"　"+v
  b.setAttribute("aria-keyshortcuts",v)
  b.append(part("span","",item.name),part("small","",pad(n)+"轮"))
  setPressed(b,v===variant)
  b.onclick=()=>{
   const keyboard=b.matches(":focus-visible")
   if(v!==variant)select(current,v,0,true)
   else {bookmark();jump(0,true)}
   if(keyboard)$("cuts").querySelector('[aria-pressed="true"]').focus({preventScroll:true})
  }
  return b
 }))
 document.title=pad(current.id)+" "+current.name+" · "+clip.name+"｜团伙作案 · 逐案放映"
 film.setAttribute("aria-label",current.name+" · "+clip.name+"实机录像")
}
function strip() {
 const length=clip.rounds.length
 takeList.style.setProperty("--count",length)
 takeList.dataset.long=String(length>3)
 takeList.replaceChildren(...clip.rounds.map((r,i)=>{
  const b=button("take","第 "+(i+1)+" 轮，"+r.mask+"，"+stamp(r.start))
  b.style.setProperty("--color",r.color)
  b.title="第 "+pad(i+1)+" 轮　"+r.mask+"　"+stamp(r.start)+" – "+stamp(r.end)
  b.setAttribute("aria-keyshortcuts",String(i+1))
  const copy=part("div"), role=part("span","role")
  role.append(part("b","",pad(i+1)),document.createTextNode(r.mask))
  copy.append(role,part("time","",stamp(r.start)))
  b.append(portrait(i),copy,part("i","ink"))
  b.onclick=()=>playTake(i)
  return b
 }))
 $("splices").replaceChildren(...[...clip.rounds.map(r=>r.start),clip.win].map(f=>{
  const i=part("i")
  i.style.left=(f/clip.frames*100)+"%"
  return i
 }))
}
function cues(i) {
 const r=clip.rounds[i]
 $("events").replaceChildren(...r.events.map(([frame,actor,name,key])=>{
  const who=actor<0?"":clip.rounds[actor].mask
  const label=[who,name,key,stamp(frame)].filter(Boolean).join("　")
  const b=button("event",label)
  b.title=label
  b.dataset.frame=frame
  if(who){
   b.style.setProperty("--color",clip.rounds[actor].color)
   b.append(part("span","",who))
  }
  b.append(document.createTextNode(name))
  if(key)b.append(part("kbd","",key))
  b.onclick=()=>jump(Math.max(r.start,frame-Math.round(.62*clip.fps)),true)
  return b
 }))
 $("events").parentElement.hidden=!r.events.length
}
function refresh(f=frameNow()) {
 if(!clip)return
 f=clamp(f,0,clip.frames)
 if(f===drawn && take>=0)return
 drawn=f
 let next=0
 for(let i=1;i<clip.rounds.length&&clip.rounds[i].start<=f;i++)next=i
 if(take!==next){
  take=next
  cues(take)
  Array.from(takeList.children).forEach((b,i)=>setCurrent(b,i===take))
 }
 Array.from(takeList.children).forEach((b,i)=>{
  const r=clip.rounds[i]
  const part=clamp((f-r.start)/(r.end-r.start),0,1)
  b.style.setProperty("--part",(part*100)+"%")
 })
 for(const b of $("events").children){
  const t=Number(b.dataset.frame)
  b.dataset.hit=String(t<=f&&f<t+clip.fps*.53)
 }
 seek.value=Math.min(clip.frames-1,f)
 const label=stamp(f)
 seek.setAttribute("aria-valuetext",label+"，第 "+(take+1)+" 轮，帧号 "+seek.value)
 $("now").textContent=label
 $("now").parentElement.title=clock(Math.floor(f/clip.fps),false)+":"+pad(f%clip.fps)+"　·　"+f+" / "+clip.frames
 $("seekbar").style.setProperty("--progress",100*f/clip.frames+"%")
}
function loop(index) {
 loopAt=index
 setPressed($("loop"),index>=0)
}
function speed(value) {
 rate=Number(value)
 film.defaultPlaybackRate=rate
 film.playbackRate=rate
 $("speed").value=String(rate)
 $("rate").textContent=rate+"×"
}
function showError(){
 if(!clip)return
 $("missing").textContent=decodeURIComponent(clip.movie).split("/").pop()
 $("failure").hidden=false
 $("start").hidden=true
}
function play() {
 const request=film.play()
 if(request)request.catch(err=>{
  if(err.name==="AbortError")return
  if(err.name==="NotAllowedError")$("start").hidden=false
  else if(film.error)showError()
  else film.controls=true
 })
}
function jump(f,run=false) {
 const n=clamp(Math.round(f),0,clip.frames-1)
 if(loopAt>=0){
  const r=clip.rounds[loopAt]
  if(n<r.start || n>=r.end)loop(-1)
 }
 // Land just inside the correct picture, including non-integral chapter times.
 const seconds=n===0?0:(n+.015)/clip.fps
 film.removeAttribute("poster")
 film.currentTime=seconds
 if(!run)$("start").hidden=true
 refresh(n)
 if(run)play()
}
function playTake(i) {
 const index=clamp(i,0,clip.rounds.length-1)
 if(loopAt>=0)loop(index)
 bookmark(index+1)
 jump(clip.rounds[index].start,true)
}
function bookmark(round=0){
 const target="#"+movieKey+(round>0?"-"+round:"")
 if(location.hash!==target){
  try{history.replaceState(null,"",target)}catch{}
 }
}
function step(n) {
 film.pause()
 jump(Math.min(clip.frames-1,frameNow())+n)
}
function toggle() {
 if(film.ended)jump(0,true)
 else if(film.paused)play()
 else film.pause()
}
function tick(){
 if(film.paused || film.ended)return
 if(loopAt>=0 && frameNow()>=clip.rounds[loopAt].end)jump(clip.rounds[loopAt].start,true)
 refresh()
 raf=requestAnimationFrame(tick)
}
function select(c,v,round=0,run=false) {
 const chosen=preferred(c,v)
 const key=pad(c.id)+chosen
 const same=key===movieKey
 loop(-1)
 if(!same){
  film.pause()
  cancelAnimationFrame(raf)
  movieKey=key
  current=c
  variant=chosen
  clip=c.cuts[chosen]
  take=-1
  $("failure").hidden=true
  $("start").hidden=false
  icon($("start"),"play","播放")
  icon($("play"),"play","播放")
  screenBox.dataset.state="ready"
  film.poster=clip.poster
  if(film.getAttribute("src")!==clip.movie){
   film.src=clip.movie
   film.load()
  }
  speed(rate)
  seek.max=clip.frames-1
  $("total").textContent=stamp(clip.frames)
  describe()
  strip()
  refresh(0)
  catalog()
 }
 round=clamp(round,0,clip.rounds.length)
 bookmark(round)
 if(run || round>0 || same){
  const start=round>0?clip.rounds[round-1].start:0
  jump(start,run)
 }
 if(run && window.matchMedia("(max-width:1020px)").matches){
  const y=$("title").getBoundingClientRect().top
  if(y<0 || y>innerHeight*.45)$("title").closest("header").scrollIntoView({block:"start"})
 }
}
function fromHash(){
 const parsed=location.hash.match(/^#(\d+)([AB])?(?:-(\d+))?$/i)
 const found=parsed && CASES.find(c=>c.id===Number(parsed[1]))
 select(found||CASES[0],parsed?.[2]?.toUpperCase()||"A",Number(parsed?.[3]||0))
}
function adjacent(delta){
 if(!shown.length)return
 const pos=shown.indexOf(current)
 const i=pos<0?(delta<0?shown.length-1:0):clamp(pos+delta,0,shown.length-1)
 if(shown[i]!==current)select(shown[i],variant,0,true)
}
async function full(){
 try{
  if(document.fullscreenElement)await document.exitFullscreen()
  else if(screenBox.requestFullscreen)await screenBox.requestFullscreen()
  else if(film.webkitEnterFullscreen)film.webkitEnterFullscreen()
  else film.controls=true
 }catch{film.controls=true}
}
document.addEventListener("fullscreenchange",()=>{
 const entered=!!document.fullscreenElement
 icon($("full"),entered?"shrink":"full",entered?"退出全屏":"全屏")
})
$("full").onclick=full
$("play").onclick=$("start").onclick=film.onclick=toggle
$("forward").onclick=()=>step(1)
$("back").onclick=()=>step(-1)
$("sound").onclick=()=>{film.muted=!film.muted}
film.onvolumechange=()=>icon($("sound"),film.muted?"mute":"sound",film.muted?"取消静音":"静音")
$("speed").onchange=e=>speed(e.target.value)
$("loop").onclick=()=>{
 if(loopAt>=0)loop(-1)
 else {
  loop(take)
  if(film.ended || frameNow()<clip.rounds[take].start)playTake(take)
 }
}
$("retry").onclick=()=>{
 $("failure").hidden=true
 film.load()
 play()
}
seek.oninput=()=>jump(Number(seek.value))
film.onerror=showError
film.onplay=()=>{
 screenBox.dataset.state="playing"
 $("failure").hidden=$("start").hidden=true
 icon($("play"),"pause","暂停")
 cancelAnimationFrame(raf)
 tick()
}
film.onpause=()=>{
 cancelAnimationFrame(raf)
 screenBox.dataset.state="paused"
 icon($("play"),"play","播放")
 refresh()
}
film.onended=()=>{
 if(loopAt>=0){playTake(loopAt);return}
 refresh(clip.frames)
 screenBox.dataset.state="ended"
 icon($("play"),"replay","重播")
 icon($("start"),"replay","重播")
 $("start").hidden=false
}
film.ontimeupdate=film.onseeked=()=>refresh()
window.addEventListener("hashchange",fromHash)
window.addEventListener("keydown",e=>{
 if(e.ctrlKey||e.metaKey||e.altKey||e.isComposing)return
 if(e.target===search || e.target instanceof HTMLSelectElement)return
 if(e.target===seek && ["Home","End"].includes(e.code))return
 const actions={
  Space:toggle,KeyK:toggle,KeyM:()=>$("sound").click(),KeyF:full,KeyL:()=>$("loop").click(),
  ArrowLeft:()=>step(e.shiftKey?-5*clip.fps:-1),ArrowRight:()=>step(e.shiftKey?5*clip.fps:1),
  ArrowUp:()=>adjacent(-1),ArrowDown:()=>adjacent(1),
  BracketLeft:()=>playTake(take-1),BracketRight:()=>playTake(take+1),
  KeyA:()=>{if(current.cuts.A)select(current,"A",0,true)},
  KeyB:()=>{if(current.cuts.B)select(current,"B",0,true)},
  Home:()=>{bookmark();jump(0)},
  End:()=>{bookmark(clip.rounds.length);jump(Math.max(0,clip.win-clip.fps),true)},
  Slash:()=>searching(true)
 }
 if(/^Digit[1-9]$/.test(e.code)&&Number(e.code.slice(-1))<=clip.rounds.length){
  e.preventDefault()
  playTake(Number(e.code.slice(-1))-1)
 } else if(actions[e.code]){
  e.preventDefault()
  if(!e.repeat || e.code==="ArrowLeft" || e.code==="ArrowRight")actions[e.code]()
 }
})
film.controls=false
fromHash()
if(film.error)showError()
