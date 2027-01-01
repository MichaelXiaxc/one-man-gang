// Injected into a disposable local copy by check_viewer.py. Never published.
(async()=>{
 const result={status:"running",width:innerWidth,height:innerHeight,clips:0,rounds:0,events:0,checks:0,progress:"start",errors:[]}
 function commit(){
  result.state=[film.readyState,film.currentTime,film.seeking,film.paused,film.error?.message]
  document.body.dataset.result=encodeURIComponent(JSON.stringify(result))
 }
 function test(ok,why){
  result.checks++
  if(!ok)throw new Error(why)
 }
 const key=(code,opt={})=>window.dispatchEvent(new KeyboardEvent("keydown",{code,bubbles:true,cancelable:true,...opt}))
 function waitFor(target,event) {
  return new Promise((resolve,reject)=>{
   const done=()=>{target.removeEventListener("error",bad);resolve()}
   const bad=()=>{target.removeEventListener(event,done);reject(new Error("media failure "+film.error?.message))}
   target.addEventListener(event,done,{once:true})
   target.addEventListener("error",bad,{once:true})
  })
 }
 function geometry(stage) {
  const root=document.documentElement
  test(root.scrollWidth<=root.clientWidth+1,stage+" horizontal scroll "+root.scrollWidth+" vs "+root.clientWidth)
  for(const id of ["title","serial","single","cuts","screen","takes","cases","events","volume-name","memo"]){
   const el=$(id), rect=el.getBoundingClientRect()
   if(!rect.width)continue
   test(rect.left>=-1 && rect.right<=root.clientWidth+1,stage+" outside "+id)
  }
  const bars=document.querySelectorAll(".controls, #takes button, .headline, #cases button, .bill-head")
  for(const el of bars){
   if(el.hidden||!el.clientWidth)continue
   test(el.scrollWidth-el.clientWidth<=2,stage+" clipped "+el.className+" "+el.scrollWidth+" vs "+el.clientWidth)
  }
  if(innerWidth>=1021&&innerHeight>=720){
   const bottom=$("events").getBoundingClientRect().bottom
   test(bottom<=innerHeight+2,stage+" events below screen "+bottom)
  }
 }
 function view() {
  test(film.currentSrc===new URL(clip.movie,document.URL).href,"Wrong resource")
  test(Math.abs(clip.frames/clip.fps-film.duration)<.002,"Duration changed "+film.duration)
  test(film.videoWidth===1600&&film.videoHeight===900,"Video size "+film.videoWidth)
  test($("failure").hidden,"Error panel")
  test($("single").href===film.currentSrc,"Movie shortcut")
  test($("takes").children.length===clip.rounds.length,"Round count")
  test($("cuts").querySelectorAll('[aria-pressed=true]').length===1,"Version count")
  test($("cases").querySelectorAll('[aria-current=true]').length===1,"Case count")
  test($("serial").textContent===pad(current.id),"Displayed number")
  test(decodeURIComponent(film.currentSrc).includes(pad(current.id)+variant+" "+current.name),"Filename")
  geometry(movieKey)
 }
 function frameCheck(number,label){
  const actual=film.currentTime*clip.fps
  test(Math.abs(actual-number)<1.005,label+" expected "+number+" got "+actual)
 }
 function pausedClick(node) {node.click();film.pause()}
 let keep=setInterval(commit,8)
 for(const evt of ["error","seeked","seeking","playing","waiting","pause","stalled","loadedmetadata"]){
  film.addEventListener(evt,()=>{result.last=evt;commit()})
 }
 addEventListener("error",ev=>{result.errors.push(String(ev.message));commit()})
 addEventListener("unhandledrejection",ev=>{result.errors.push(String(ev.reason));commit()})
 commit()
 try{
  film.muted=true
  if(film.readyState<1)await waitFor(film,"loadedmetadata")
  result.progress="metadata";commit()
  view()
  if(TEST_BOOKMARK){
   if(film.readyState<2)await waitFor(film,"loadeddata")
   if(film.seeking)await waitFor(film,"seeked")
   const [edition,n]=TEST_BOOKMARK.split("-")
   test(movieKey===edition,"Wrong bookmarked film")
   test(take===Number(n)-1,"Wrong bookmarked take "+take)
   frameCheck(clip.rounds[take].start,"bookmarked take")
   test(film.paused,"Unexpected autoplay")
   test(!film.poster,"Poster remained after opening bookmark")
   result.bookmark=TEST_BOOKMARK
   result.clips++
   result.rounds++
   geometry(TEST_BOOKMARK)
  }else if(!TEST_MEDIA){
   for(const c of CASES)for(const v of Object.keys(c.cuts)){
    select(c,v)
    result.clips++
    for(let i=0;i<clip.rounds.length;i++){
     refresh(clip.rounds[i].start)
     geometry(movieKey+" take "+(i+1))
     result.rounds++
    }
   }
   const active=links.get(current).getBoundingClientRect()
   const folder=casesList.getBoundingClientRect()
   test(active.top>=folder.top-2&&active.bottom<=folder.bottom+2,"Selected film outside catalogue")
   volume.selectedIndex=volume.options.length-1
   volume.dispatchEvent(new Event("change"))
   test(shown.every(c=>String(c.group)===volume.value),"Last volume visibility")
   geometry("filtered")
  }else{
   const start=waitFor(film,"playing")
   $("start").click()
   await start
   test(!film.paused&&$("start").hidden,"Initial playback")
   key("Space")
   test(film.paused,"Pause shortcut")
   if(clip.rounds.length>1){
    result.progress="loop through first splice";commit()
    const r=clip.rounds[0]
    const arrived=waitFor(film,"seeked")
    jump(r.end-2)
    await arrived
    key("KeyL")
    test(loopAt===0,"First loop armed")
    const repeated=waitFor(film,"seeked")
    await film.play()
    await repeated
    film.pause()
    test(take===0&&frameNow()>=r.start&&frameNow()<r.first,"Loop crosses the wrong splice")
    key("KeyL")
    result.loop=true
   }
   $("speed").value="0.5"
   $("speed").dispatchEvent(new Event("change"))
   test(film.playbackRate===.5,"Playback speed")
   for(const c of CASES)for(const v of Object.keys(c.cuts)){
    result.progress=pad(c.id)+v+" metadata";commit()
    if(current!==c||variant!==v){
     const loaded=waitFor(film,"loadedmetadata")
     if(current===c)pausedClick($("cuts").querySelector('[data-cut="'+v+'"]'))
     else select(c,v)
     await loaded
    }
    view()
    result.clips++
    test(film.playbackRate===.5,"Playback speed not retained")
    for(let i=0;i<clip.rounds.length;i++){
     result.progress=movieKey+" take "+i;commit()
     const r=clip.rounds[i]
     const landed=waitFor(film,"seeked")
     pausedClick($("takes").children[i])
     await landed
     frameCheck(r.start,"round")
     test(take===i,"Current round")
     if(result.rounds<20)test(location.hash==="#"+movieKey+"-"+(i+1),"Wrong chapter bookmark")
     test($("takes").children[i].getAttribute("aria-current")==="true","Missing selected round")
     geometry(result.progress)
     for(const [n,event] of [...$("events").children].entries()){
      const marker=r.events[n]
      test(Number(event.dataset.frame)===marker[0],"Incorrect event chip")
      result.progress=movieKey+" take "+i+" marker "+n
      const target=Math.max(r.start,marker[0]-Math.round(.62*clip.fps))
      const decoded=waitFor(film,"seeked")
      pausedClick(event)
      await decoded
      frameCheck(target,"event")
      test(!film.seeking&&film.readyState>=2,"Event picture did not decode")
      result.events++
     }
     result.rounds++
    }
    const landed=waitFor(film,"seeked")
    jump(clip.win)
    await landed
    key("ArrowLeft")
    frameCheck(clip.win-1,"left")
    key("ArrowRight")
    frameCheck(clip.win,"right")
    key("KeyL")
    test(loopAt===take,"Loop toggle")
    key("KeyL")
    test(loopAt===-1,"Loop release")
   }
   result.progress="navigation";commit()
   key("Slash")
   test(document.activeElement===search,"Search shortcut")
   search.value=CASES[0].object
   search.dispatchEvent(new Event("input"))
   test(shown.some(s=>s===CASES[0]),"Loot search")
   search.value="no-title-matches"
   search.dispatchEvent(new Event("input"))
   test(shown.length===0&&!$("empty").hidden,"No-match state")
   $("dismiss").click()
   test(shown.length===CASES.length,"Clear search")
   volume.selectedIndex=1
   volume.dispatchEvent(new Event("change"))
   test(shown.length>0 && shown.every(c=>c.group===CASES[0].group),"Chapter filter")
   volume.selectedIndex=0
   volume.dispatchEvent(new Event("change"))
   const first=CASES[0]
   const enter=waitFor(film,"playing")
   links.get(first).click()
   await enter
   test(current===first,"Case selection")
   film.pause()
   if(first.cuts.A&&first.cuts.B){
    const other=variant==="A"?"B":"A"
    const loaded=waitFor(film,"loadedmetadata")
    key("Key"+other)
    film.pause()
    await loaded
    test(variant===other,"Version shortcut")
    view()
   }
   if(volume.options.length>2){
    result.progress="filtered navigation"
    volume.selectedIndex=volume.options.length-1
    volume.dispatchEvent(new Event("change"))
    const loaded=waitFor(film,"loadedmetadata")
    key("ArrowDown")
    film.pause()
    await loaded
    test(current===shown[0],"Arrow navigation left the selected volume")
    view()
   }
   result.progress="missing file and retry"
   const missing=new Promise(resolve=>film.addEventListener("error",resolve,{once:true}))
   film.src="nonexistent-test-movie.mp4"
   await missing
   test(!$("failure").hidden&&$("missing").textContent.endsWith(".mp4"),"Missing movie not identified")
   const restored=waitFor(film,"loadedmetadata")
   film.src=clip.movie
   pausedClick($("retry"))
   await restored
   view()
   result.retry=true
   test(result.errors.length===0,"Browser exceptions")
  }
  result.status="ok";result.progress="finished"
 }catch(err){
  result.status="failed"
  result.errors.push(err.message)
 }finally{
  clearInterval(keep)
  film.pause()
  commit()
 }
})()
