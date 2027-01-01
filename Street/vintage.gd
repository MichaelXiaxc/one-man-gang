extends RefCounted
## The player can reopen old photographs, even for sets which were rebuilt.
## This only reconstructs the physical scenery. Never run this for live play.
static func dress(world):
    var plans=preload("res://plans.gd").new()
    plans.s=world
    world.vintage=true
    world.devices=[]
    world.gates=[]
    world.belts=[]
    world.rule=null
    var goal
    var s=world
    match world.level:
        4:
            goal=Vector2(5.15,-5.15)
            s.blocks=[Rect2(-12.9,-.23,6.9,.46),Rect2(-1.5,-.23,9.15,.46),Rect2(10.9,-.23,2.2,.46),Rect2(-12.9,-7.7,4.5,5.4)]
            s.fences=[Rect2(-6,-.23,4.5,.46)]
            s.shelves=[Rect2(-.2,-5.1,2.1,3.15),Rect2(1.45,2.2,4.15,1.34)]
            plans.belt(7.63,-1.42,3.3,2.84,Vector2.UP)
        5:
            goal=Vector2(4.43,-4.95)
            s.blocks=[Rect2(2.1,-7.9,.5,4.1),Rect2(2.1,-.5,.5,2.2),Rect2(6.65,1.2,6.5,.5),Rect2(-1.8,-3.3,1.95,3.4),Rect2(-9.8,-1.6,4.65,1.15)]
            s.fences=[Rect2(2.6,1.2,4.05,.5)]
            s.shelves=[Rect2(5.15,-4.04,1.56,2.77),Rect2(-5.3,-5.18,3.12,1.35)]
            plans.gate(2.1,-3.8,.5,3.3,"glass","西门")
            plans.device(4.75,3.62,"hold","东锁 · 展柜 E")
            plans.device(-9.35,-4.95,"hold","西锁 · 大门 E",0)
        11:
            # A spiral with two one-way stairs. Two passes to reach the street.
            goal=Vector2(-6.28,-5.25)
            s.blocks=[Rect2(-9.18,-2.42,5.83,.42),Rect2(1.12,-2.42,11.9,.42),Rect2(-12.95,1.8,9.6,.42),Rect2(1.12,1.8,7.95,.42)]
            s.fences=[Rect2(-3.35,-2.42,4.47,.42),Rect2(-3.35,1.8,4.47,.42)]
            s.shelves=[Rect2(3.25,-5.75,6.42,1.55),Rect2(4.68,-1.43,1.65,1.42)]
            plans.belt(9.02,.87,3.75,2.55,Vector2.UP)
            plans.belt(-12.85,-3.34,3.72,2.5,Vector2.UP)

    if world.level==11:plans.cue(3.04,-.59,"整点",556,658)
    for d in world.devices:d["src"]=-1
    world.items.loot.p=goal
    if world.level==5:world.items.loot.erase("fixed")
    plans.s=null
