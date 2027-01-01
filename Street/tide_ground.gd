extends RefCounted
## Cut the walking surface into actual meshes. Only the vertical lining
## crosses the waterline. No transparent overlap or depth bias is needed.
const Plan=preload("res://atlas_tide.gd")
const LEFT:=-12.65
const RIGHT:=12.55
const NORTH:=-7.43
const SOUTH:=8.12
var mesh:=SurfaceTool.new()

func bake(root:Node3D,chapter:int,material:ShaderMaterial) -> void:
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	match chapter:
		29:
			var left:=Plan.WEST_TANK
			var right:=Plan.EAST_TANK
			_rect(LEFT,NORTH,left.position.x,SOUTH)
			_rect(left.position.x,NORTH,left.end.x,left.position.y)
			_rect(left.position.x,left.end.y,left.end.x,SOUTH)
			_rect(left.end.x,NORTH,right.position.x,SOUTH)
			_rect(right.position.x,NORTH,right.end.x,right.position.y)
			_rect(right.position.x,right.end.y,right.end.x,SOUTH)
			_rect(right.end.x,NORTH,RIGHT,SOUTH)
			for well:Rect2 in [left,right]:
				_rim(_corners(well),-1.4)
				_rect(well.position.x,well.position.y,well.end.x,well.end.y,-1.4)
		30:
			var basin:=Plan.POST_POOL
			var pier:=Plan.POST_PIER
			var ramp:=Plan.POST_RAMP
			_rect(LEFT,NORTH,RIGHT,basin.position.y)
			_rect(LEFT,basin.position.y,basin.position.x,SOUTH)
			_rect(basin.end.x,basin.position.y,RIGHT,SOUTH)
			_rect(basin.position.x,basin.end.y,ramp.position.x,SOUTH)
			_rect(ramp.end.x,basin.end.y,basin.end.x,SOUTH)
			_rect(ramp.position.x,ramp.end.y,ramp.end.x,SOUTH)
			_rect(pier.position.x,pier.position.y,pier.end.x,pier.end.y)
			_rim(_corners(pier),-.52,true)
			var outline:=_corners(basin)
			outline.insert(3,Vector2(ramp.end.x,basin.end.y))
			outline.insert(4,ramp.position)
			for i in outline.size():
				if i!=3:_wall(outline[i],outline[(i+1)%outline.size()],-.531)
			# A continuous sloping slip runs from water to pavement.
			var x0:=ramp.position.x
			var x1:=ramp.end.x
			var z0:=ramp.position.y
			var z1:=ramp.end.y
			var a:=Vector3(x0,-.151,z0)
			var b:=Vector3(x1,-.151,z0)
			var c:=Vector3(x1,0,z1)
			var d:=Vector3(x0,0,z1)
			_quad(a,b,c,d,Vector3(0.,z1-z0,-.151).normalized())
			_tri(a,d,Vector3(x0,0,z0),Vector3.RIGHT)
			_tri(b,c,Vector3(x1,0,z0),Vector3.LEFT)
		31:
			var center:=Plan.SUSHI_CENTER
			var radius:=Plan.SUSHI_RADIUS
			_rect(LEFT,NORTH,center.x-radius,SOUTH)
			_rect(center.x+radius,NORTH,RIGHT,SOUTH)
			for i in 64:
				var a:=PI*i/64.
				var b:=PI*(i+1)/64.
				var x0:=center.x-radius*cos(a)
				var x1:=center.x-radius*cos(b)
				for side:float in [-1.,1.]:
					var end:=NORTH if side<0. else SOUTH
					var z0:=center.y+side*radius*sin(a)
					var z1:=center.y+side*radius*sin(b)
					var p:=Vector2(x0,z0)
					var q:=Vector2(x1,z1)
					_strip(p,q,Vector2(x1,end),Vector2(x0,end))
					if side<0.:_wall(p,q,-.536)
					else:_wall(q,p,-.536)
		32:
			_cutout(Plan.DUCK_POOL,-.282,false)
		33:
			_cutout(Plan.DRY_DOCK,-.72,true)
		34:
			var p:=Plan.MOON_POOL
			_rect(LEFT,NORTH,RIGHT,p[0].y)
			_rect(LEFT,p[3].y,RIGHT,SOUTH)
			_rect(LEFT,p[0].y,p[0].x,p[5].y)
			_rect(p[1].x,p[1].y,RIGHT,p[2].y)
			_strip(p[5],p[4],Vector2(LEFT,p[4].y),Vector2(LEFT,p[5].y))
			_strip(p[2],p[3],Vector2(RIGHT,p[3].y),Vector2(RIGHT,p[2].y))
			_rim(p,-.53)
	_rim([Vector2(LEFT,NORTH),Vector2(RIGHT,NORTH),Vector2(RIGHT,SOUTH),Vector2(LEFT,SOUTH)],-1.454,true)
	var ground:=MeshInstance3D.new()
	ground.name="Walkable quay"
	ground.mesh=mesh.commit()
	ground.material_override=material
	ground.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(ground)

func _corners(rect:Rect2) -> Array:
	return [rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)]

func _cutout(rect:Rect2,bottom:float,solid:bool) -> void:
	_rect(LEFT,NORTH,RIGHT,rect.position.y)
	_rect(LEFT,rect.end.y,RIGHT,SOUTH)
	_rect(LEFT,rect.position.y,rect.position.x,rect.end.y)
	_rect(rect.end.x,rect.position.y,RIGHT,rect.end.y)
	_rim(_corners(rect),bottom)
	if solid:_rect(rect.position.x,rect.position.y,rect.end.x,rect.end.y,bottom)

func _rim(polygon:Array,depth:float,outward:=false) -> void:
	for i in polygon.size():
		var a:Vector2=polygon[i]
		var b:Vector2=polygon[(i+1)%polygon.size()]
		if outward:_wall(b,a,depth)
		else:_wall(a,b,depth)

func _wall(a:Vector2,b:Vector2,depth:float) -> void:
	var normal:=Vector3(a.y-b.y,0,b.x-a.x).normalized()
	_quad(Vector3(a.x,0,a.y),Vector3(b.x,0,b.y),Vector3(b.x,depth,b.y),Vector3(a.x,depth,a.y),normal)

func _rect(x0:float,z0:float,x1:float,z1:float,y:=0.) -> void:
	_quad(Vector3(x0,y,z0),Vector3(x1,y,z0),Vector3(x1,y,z1),Vector3(x0,y,z1),Vector3.UP)

func _strip(a:Vector2,b:Vector2,c:Vector2,d:Vector2) -> void:
	_quad(Vector3(a.x,0,a.y),Vector3(b.x,0,b.y),Vector3(c.x,0,c.y),Vector3(d.x,0,d.y),Vector3.UP)

func _quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,n:Vector3) -> void:
	_tri(a,b,c,n)
	_tri(a,c,d,n)

func _tri(a:Vector3,b:Vector3,c:Vector3,n:Vector3) -> void:
	mesh.set_normal(n)
	mesh.add_vertex(a)
	if (b-a).cross(c-a).dot(n)>0.:
		mesh.add_vertex(c)
		mesh.add_vertex(b)
	else:
		mesh.add_vertex(b)
		mesh.add_vertex(c)

