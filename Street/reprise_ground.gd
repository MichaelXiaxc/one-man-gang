extends "res://tide_ground.gd"
## Keep the quay and its circular opening identical to the earlier venues.
## Elsewhere split the floor at each edge of the raised or sunken work.
const Atlas=preload("res://atlas_reprise.gd")

func bake(root:Node3D,chapter:int,material:ShaderMaterial) -> void:
	if chapter==50 or chapter==53:
		super.bake(root,31 if chapter==50 else 29,material)
		return
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	match chapter:
		49:_balconies()
		55:_cutout(Atlas.PIANO_DOCK,-.92,false)
		56:_orchestra()
		_:_rect(LEFT,NORTH,RIGHT,SOUTH)
	_rim([Vector2(LEFT,NORTH),Vector2(RIGHT,NORTH),Vector2(RIGHT,SOUTH),Vector2(LEFT,SOUTH)],-1.36,true)
	var deck:=MeshInstance3D.new()
	deck.name="Reprise floor"
	deck.mesh=mesh.commit()
	deck.material_override=material
	deck.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(deck)

func _balconies() -> void:
	var pot:=Atlas.SOUP_POOL
	var east:=Atlas.EAST_RAMP
	var west:=Atlas.WEST_RAMP
	var mid:=Atlas.BOX_GALLERY
	var h:=Atlas.BALCONY_Y
	_rect(LEFT,NORTH,west.position.x,pot.position.y)
	_rect(east.end.x,NORTH,RIGHT,pot.position.y)
	_rect(mid.position.x,NORTH,mid.end.x,mid.end.y,h)
	_ramp(west,.0,h)
	_ramp(east,h,.0)
	_rect(LEFT,pot.position.y,pot.position.x,pot.end.y)
	_rect(pot.end.x,pot.position.y,RIGHT,pot.end.y)
	_rect(LEFT,pot.end.y,RIGHT,SOUTH)
	_rim(_corners(pot),-.502)
	for box:Rect2 in [Atlas.WEST_BOX,Atlas.EAST_BOX]:
		var ring:=_corners(box)
		_rect(box.position.x,box.position.y,box.end.x,box.end.y,h)
		for i in 4:
			if box==Atlas.WEST_BOX and i==0:continue
			var p:Vector2=ring[(i+1)%4]
			var q:Vector2=ring[i]
			_quad(Vector3(p.x,h,p.y),Vector3(q.x,h,q.y),Vector3(q.x,-.346,q.y),
				Vector3(p.x,-.346,p.y),Vector3(p.y-q.y,0,q.x-p.x).normalized())
	_quad(Vector3(mid.position.x,h,NORTH),Vector3(mid.end.x,h,NORTH),
		Vector3(mid.end.x,.0,NORTH),Vector3(mid.position.x,.0,NORTH),Vector3.FORWARD)

func _ramp(span:Rect2,h0:float,h1:float) -> void:
	var a:=span.position.x
	var b:=span.end.x
	var z:=span.end.y
	var u:=Vector3(a,h0,NORTH)
	var v:=Vector3(b,h1,NORTH)
	var w:=Vector3(b,h1,z)
	var p:=Vector3(a,h0,z)
	_quad(u,v,w,p,Vector3(h0-h1,b-a,0.).normalized())
	var low:=a if h0>h1 else b
	_tri(u,v,Vector3(low,.0,NORTH),Vector3.FORWARD)
	_tri(p,w,Vector3(low,.0,z),Vector3.BACK)

func _orchestra() -> void:
	var shafts:=[Atlas.ORCHESTRA,Atlas.EAST_WELL,Atlas.GLASS_STREET]
	var xs:=[LEFT,RIGHT]
	var zs:=[NORTH,SOUTH]
	for well:Rect2 in shafts:
		xs.append_array([well.position.x,well.end.x])
		zs.append_array([well.position.y,well.end.y])
		var bottom:=Atlas.GLASS_BED_Y if well==Atlas.GLASS_STREET else Atlas.SHAFT_Y
		_rim(_corners(well),bottom)
		_rect(well.position.x,well.position.y,well.end.x,well.end.y,bottom)
	xs.sort()
	zs.sort()
	for j in zs.size()-1:
		for i in xs.size()-1:
			var p:=Vector2((xs[i]+xs[i+1])*.5,(zs[j]+zs[j+1])*.5)
			var cut:=false
			for well:Rect2 in shafts:
				if well.has_point(p):cut=true
			if not cut:_rect(xs[i],zs[j],xs[i+1],zs[j+1])

