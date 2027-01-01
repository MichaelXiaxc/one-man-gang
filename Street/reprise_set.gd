extends "res://luna_set.gd"

## Some props have travelled from the previous stage. Build them with
## the original tool and material, and keep animation on the same clock.
const Atlas=preload("res://atlas_reprise.gd")
var _visitors:Array=[]

func borrow(workshop:GDScript):
	var builder=workshop.new()
	builder.prepare(stage)
	_visitors.append(builder)
	return builder

func live(frame) -> void:
	for visitor in _visitors:visitor.live(frame)

func animate(t:float) -> void:
	super.animate(t)
	for visitor in _visitors:visitor.animate(t)

func fade(group_root:Node3D,area:Rect2) -> void:
	stage.props.append([area,group_root.find_children("*","GeometryInstance3D",true,false),.0,.0])

func pipe_rect(g:Geo,rect:Rect2,h:float,width:float,color:String,finish:=S) -> void:
	var a:=rect.position
	var b:=rect.end
	var q:=rect.get_center()
	for x in [a.x,b.x]:g.box(x,h,q.y,width,width,rect.size.y+width,color,finish)
	for z in [a.y,b.y]:g.box(q.x,h,z,rect.size.x-width,width,width,color,finish)

func rim_studs(g:Geo,r:Rect2,y:float,step:float,d:float,c:String,finish:=S) -> void:
	for side in [-.5,.5]:
		for orient in 2:
			var w:=r.size.x if orient==0 else r.size.y
			var parts:=maxi(1,roundi(w/step))
			for k in parts:
				var u:float=(k+.5)/parts-.5
				var p:=r.get_center()+r.size*(Vector2(u,side) if orient==0 else Vector2(side,u))
				g.tube(p.x,y,p.y,d,.029,d,c,finish)

