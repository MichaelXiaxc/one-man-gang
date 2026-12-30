// Offline unit test of the exported viewer, using Node 18+ and no browser.
// From workspace root: node review4/viewer_check.cjs
'use strict'
const fs=require("node:fs"),vm=require('node:vm'),assert=require('node:assert/strict')
const crypto=require('node:crypto'),path=require('node:path')
const root=__dirname
const dir=path.join(__dirname,'..','现场版')
const source=fs.readFileSync(path.join(dir,'逐案放映.html'),'utf-8')
const proof=name=>JSON.parse(fs.readFileSync(path.join(root,'recordings',name+'.json'),'utf-8'))
const records=proof('index')
function verifyFile(name,metadata){
 const full=path.join(dir,name)
 assert.equal(fs.statSync(full).size,metadata.bytes)
 assert.equal(crypto.createHash('sha256').update(fs.readFileSync(full)).digest('hex'),metadata.sha256)
}
const complete=proof("compilation")
const movie="十六案官方解法.mp4"
assert(source.includes('src="'+movie+'"'))
assert(source.includes('href="'+movie+'"'))
assert.equal(records.length,16)
assert(!source.includes('src="http'))
assert(!source.includes('__DATA__'))
verifyFile(movie,complete)
const finalVideo='四案全员撤离.mp4',summary=proof('highlights')
assert(source.includes('团伙作案 · 现场版 · 逐案放映'))
assert.equal(summary.source_frames_verified,true)
assert(source.includes('href="'+finalVideo+'"'))
verifyFile(finalVideo,summary)
let offset=0
for(const r of records.slice(12)){
 const first=r.rounds.at(-1).start,length=r.frames-first
 const chapter=summary.chapters[r.id-13]
 assert.equal(chapter.id,r.id)
 assert.equal(chapter.source_frame,first)
 assert.equal(chapter.start,offset)
 assert.equal(chapter.frames,length)
 assert.equal(r.summary.escaped,r.summary.count)
 assert(r.summary.stars.every(Boolean))
 offset+=length
}
assert.equal(summary.decoded_frames,offset)
assert(Math.abs(summary.samples_per_channel-offset*1600)<1024)
console.log('Final rounds SHA-256 and chapters verified',summary.sha256)
console.log('Compilation SHA-256 verified',complete.sha256)
let count=0,rounds=0
for(const r of records){
 assert.equal(r.start,count)
 assert.equal(r.hz,60)
 assert.equal(r.fps,30)
 assert.equal(r.frames,r.checks.decoded_frames)
 assert.deepEqual(r.sources,records[0].sources)
 assert.equal(r.rounds.length,r.notes.length)
 assert.equal(r.summary.count,r.rounds.length)
 assert(r.rounds.at(-1).events.some(e=>e.tag==='win'&&e.id===r.winner-1))
 assert(r.rounds.at(-1).events.some(e=>e.tag==='handoff'&&e.id===r.winner-1))
 verifyFile('官方解法/'+r.file,r.checks)
 count+=r.frames;rounds+=r.rounds.length
 console.log(String(r.id).padStart(2,'0'),r.name,'rounds',r.rounds.length,'frames',r.frames,'verified')
}
assert.equal(complete.decoded_frames,count)
assert(Math.abs(complete.samples_per_channel-count*1600)<1024)
console.log('Identical source manifests. Verified',count,'frames in receipts,',rounds,'rounds.')
// Exercise the exported, unmodified inline script. Stub only browser APIs.
// Media is checked against the frame-by-frame decoder receipts above.
const elements={};
class El{
 constructor(tag){this.tag=tag;this.children=[];this.style={setProperty:(s,v)=>{this.style[s]=v}};this.paused=true;this.currentTime=0}
 replaceChildren(...children){this.children=children}
 append(...a){this.children.push(...a)}
 setAttribute(a,v){this[a]=v}
 play(){this.paused=false;this.onplay();return Promise.resolve()}
 pause(){this.paused=true;this.onpause()}
}
const doc={
  getElementById:id=>elements[id], querySelector:sel=>elements[sel], createElement:tag=>new El(tag),createTextNode:text=>text,
}
for(const match of source.matchAll(/<(\w+) [^>]*id="([^"]+)"/g)) elements[match[2]]=new El(match[1])
elements["#transport input"]=new El("input")
for(const label of [".25x",".5x","1x","1.5x"]){const b=new El('button');b.textContent=label;elements.speed.append(b)}
const window={}
vm.runInNewContext(source.split('<script>')[1].split('</script>')[0],{window,document:doc})
assert.equal(elements.scenes.children.length,16)
let time=0,keyCount=0,pressCount=0
for(const [i,row] of records.entries()){
 const [button,link]=elements.scenes.children[i].children;assert.equal(link.href,"官方解法/"+row.file)
 assert.equal(button.children[0].textContent,String(i+1).padStart(2,'0'))
 assert.equal(button.children[1].textContent,row.name)
 button.onclick()
 assert(!elements.movie.paused)
 assert.equal(elements.movie.currentTime,time/30)
 assert.equal(elements.single.href,'官方解法/'+row.file)
 assert(fs.existsSync(path.join(dir,elements.single.href)))
 assert.equal(button["aria-current"],"true")
 assert.equal(elements.scenes.children.filter(x=>x.children[0]["aria-current"]==="true").length,1)
 assert(elements.shots.children.length>=row.rounds.length+1)
 for(const shot of elements.shots.children){
  shot.onclick()
  const when=elements.movie.currentTime*30-time
  const r=row.rounds.findLastIndex(x=>x.start<=when+.075)
  assert(r>=0);assert(when<row.frames)
  assert(elements.round.textContent.endsWith(row.rounds[r].mask))
  assert.equal(elements.advice.textContent,row.notes[r])
  keyCount++
 }
 for(const rd of row.rounds){
   elements.movie.currentTime=(time+rd.start)/30;elements.movie.ontimeupdate()
   assert.equal(elements.timing.children.length,rd.buttons.length+1)
   for(const [j,b] of rd.buttons.entries()){
      const press=elements.timing.children[j+1]
      assert.equal(press.children[0].textContent,b.key)
      assert(Math.abs(parseFloat(press.children[1].textContent)-(row.limit-b.t/row.hz))<.0051)
      press.onclick()
      assert(Math.abs(elements.movie.currentTime-(time+Math.max(rd.start,b.frame-21))/30)<1e-5)
      elements.movie.currentTime=(time+b.frame)/30;elements.movie.ontimeupdate()
      assert.equal(press['aria-current'],'true')
      pressCount++
   }
 }
 time+=row.frames
}
let t=elements.movie.currentTime
window.onkeydown({code:'ArrowRight',preventDefault(){}})
assert.equal(elements.movie.currentTime,Math.round(t*30+1)/30)
assert(elements.movie.paused)
window.onkeydown({code:'ArrowLeft',preventDefault(){}})
assert.equal(elements.movie.currentTime,t)
window.onkeydown({code:'Space',preventDefault(){}})
assert(!elements.movie.paused)
assert.equal(elements['#transport input'].max,time/30)
for(const b of elements.speed.children){b.onclick();elements.movie.onratechange();assert.equal(b['aria-pressed'],'true')}
console.log('Viewer controls verified',records.length,'chapters and',keyCount,'timed actions and',pressCount,'key presses')
console.log("PASS")

