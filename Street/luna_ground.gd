extends "res://tide_ground.gd"
## The low west landing in the last chapter shares its long edge with
## the river. Only the two small cheeks rise to the walking datum.
const Site=preload("res://atlas_luna.gd")
const WATERLINE:=-.151

func bake(root:Node3D,chapter:int,material:ShaderMaterial) -> void:
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	match chapter:
		41:_cutout(Site.MIRROR_POOL,-.439,false)
		48:_river()
		_:_rect(LEFT,NORTH,RIGHT,SOUTH)
	_rim([Vector2(LEFT,NORTH),Vector2(RIGHT,NORTH),Vector2(RIGHT,SOUTH),Vector2(LEFT,SOUTH)],-.881,true)
	var deck:=MeshInstance3D.new()
	deck.name="Festival floor"
	deck.mesh=mesh.commit()
	deck.material_override=material
	deck.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(deck)

func _river() -> void:
	var p:=Site.MOON_POOL
	var ramp:=Site.MOON_RAMP
	var x0:=ramp.position.x
	var x1:=ramp.end.x
	var z0:=ramp.position.y
	var z1:=ramp.end.y
	_rect(LEFT,NORTH,RIGHT,p[0].y)
	_rect(LEFT,p[0].y,p[0].x,p[5].y)
	_rect(p[1].x,p[1].y,RIGHT,p[2].y)
	_strip(p[5],p[4],Vector2(LEFT,z0),Vector2(LEFT,p[5].y))
	_strip(p[2],p[3],Vector2(RIGHT,z0),Vector2(RIGHT,p[2].y))
	_rect(LEFT,z0,x0,SOUTH)
	_rect(x1,z0,RIGHT,SOUTH)
	_rect(x0,z1,x1,SOUTH)
	for i in p.size():
		if i==3:
			_wall(p[3],Vector2(x1,z0),-.465)
			_wall(Vector2(x0,z0),p[4],-.465)
		else:_wall(p[i],p[(i+1)%p.size()],-.465)
	var a:=Vector3(x0,WATERLINE,z0)
	var b:=Vector3(x1,WATERLINE,z0)
	var c:=Vector3(x1,0,z1)
	var d:=Vector3(x0,0,z1)
	_quad(a,b,c,d,Vector3(0.,z1-z0,WATERLINE).normalized())
	_tri(a,d,Vector3(x0,0,z0),Vector3.RIGHT)
	_tri(b,c,Vector3(x1,0,z0),Vector3.LEFT)
