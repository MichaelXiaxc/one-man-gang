extends "r2.gd"
const Ice=preload("res://floe.gd")
func _initialize():
    for n in range(23,29):
        var r=delivery(n)
        var s=r.s
        var alt=replay(n,Second.commands(n))
        check(s.report().stars.count(true)==3 and s.report().special,"case %d featured run"%n)
        check(alt.won and alt.events!=s.events and alt.passes!=s.passes or alt.won and alt.actors.size()!=s.actors.size(),"case %d different finish"%n)
        var clean=r.plans.duplicate(true)
        var last=r.plans[-1].size()-1
        clean[-1][last]=S.command()
        if s.winner==s.actors.size()-1:
            check(not replay(n,clean).won,"stopping at the bumper does not count")
        var state=s.photo()
        var z=replay(n,r.plans)
        check(z.photo()==state and z.events==s.events,"exact resimulation after a rewind %d"%n)
        var st=s.show
        var b=alt.show
        match n:
            23:
                check(st.lure!=st.flight and st.swaps>0 and st.rob==0,"bird distracted by the mirror trades a real coin")
                check(b.brave>0 and b.lure<0,"shoo on a dive without the mirror")
            24:
                check(st.soot<=0.001 and st.masters.size()==2 and st.carted,"two jets and a trolley knock the clean cat loose")
                check(not b.carted and b.soot<=.001,"rebound with only the pressure gun")
            25:
                check(st.sprung and st.help.size()==2 and st.count==0,"both moving sheet ends spring an intact rabbit")
                check(b.cushion and not b.sprung,"a pillow can break a fall")
            26:
                check(st.fetch>=0 and st.returner==st.fetch and st.over>=1.086 and st.cleared,"mid-leap photo leaves the dolly")
                check(b.cleared and b.fetch==-1,"track from the camera instead")
            27:
                check(st.cards>=6 and st.cut and st.spoiled==0,"two cascades meet before the serving tray reaches the soup")
                check(b.cards<=3 or not b.cut,"cloth-only alternative")
            28:
                check(st.split==0 and st.cored and st.untied==1 and st.cart==0 and st.flood<0 and st.recovered>=0,"cast off using the cart and catch the fossil dry")
                check(b.split==1 and b.jets.size() and b.cored and b.cart<0 and b.mass>st.mass,"water-gun reaction can drive the heavy half")
                var raw=S.new(28)
                for k in 4:raw.rule._chip(raw,Ice.crack(0,k),0)
                check(raw.show.split<0,"the last seam still holds the block")
                for k in [4,5]:raw.rule._chip(raw,Ice.crack(0,k),0)
                check(raw.show.split==0 and not raw.show.cored and not raw.can_move(Vector2(-3.,.5)),"fully cut, with a core and no walking on water")
                var spot=raw.show.ice+Vector2(0.,1.)
                raw.rule._thrust(raw,spot,Vector2(2.,0.),0)
                check(raw.show.spin<-.1,"off-axis force torques the floe")
                raw.show.v=Vector2(-7.,0.)
                raw.rule._impact(raw,raw.show.ice,Vector2.RIGHT,false)
                check(raw.show.toll==1 and not raw.show.cored,"tyres bounce, no shatter")
                raw.show.rattled=-80
                raw.show.v=Vector2(-7.,0.)
                raw.rule._impact(raw,raw.show.ice,Vector2.RIGHT,true)
                check(raw.show.cored and raw.items.loot.air>0,"a timber strike releases the fossil")
    print("R4 physics failures=",errors)
    quit(1 if errors else 0)
