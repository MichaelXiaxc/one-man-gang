extends RefCounted
## The saved case id belongs to its set even when a different running order is cut.
const ORDER=[1,2,4,3,6,5,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56]
const CHAPTERS=["街角失窃","午夜专列","不夜游园","南港轶事","风起云涌","长街月满","最后一票"]
const PER_CHAPTER=8
# Crew credited on the A print, by persistent case ID.
const CALLS=[0,3,2,2,2,3,2,2,2,2,2,2,2,3,2,3,6,2,2,2,2,2,2,2,2,3,2,2,2,2,2,3,2,2,3,2,2,2,3,3,2,2,2,2,3,2,2,3,3,3,3,3,3,3,3,4,6]

static func number(id:int)->int:
    return ORDER.find(id)+1

static func id_at(num:int)->int:
    return ORDER[clampi(num,1,ORDER.size())-1]

static func group(id:int)->int:
    return floori((number(id)-1)/float(PER_CHAPTER))

static func after(id:int)->int:
    var n:=number(id)
    return id_at(n+1) if n<ORDER.size() else 0

static func goals(id:int,par:int,edition:=3)->Array:
    var ledger=preload("res://ledger.gd")
    # Preserve the ticket text on films made before the ensemble scoring pass.
    if edition<3 and id<17:
        var old="空中接力" if id==4 else ("两次空接 · 全员撤离" if id==11 else "全员撤离")
        return ["不超过 %d 人"%(3 if id==11 else par),ledger.DUTIES.get(id,"零财产损失"),old]
    var first="全员撤离"
    var third="同伙接应"
    return [first,ledger.DUTIES.get(id,"零财产损失"),ledger.TEAM.get(id,third)]
