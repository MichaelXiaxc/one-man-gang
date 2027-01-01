extends "res://tide_set.gd"
## Flat metal stampings. Give the profile in local XY, extruded along Z.
## Concave outlines work too, useful for spanner jaws and flight surfaces.
func plate(g:Geo,tag:String,profile:PackedVector2Array,at:Vector3,size:Vector3,col:String,finish:=S,rot:=Vector3.ZERO) -> void:
	var kind:="gale_cut_"+tag
	if not g.assets.has(kind):
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var outline:=profile.duplicate()
		if Geometry2D.is_polygon_clockwise(outline):outline.reverse()
		var idx:=Geometry2D.triangulate_polygon(outline)
		for i in outline.size():
			var p:=outline[i]
			var q:=outline[(i+1)%outline.size()]
			var a:=Vector3(p.x,p.y,-.5)
			var b:=Vector3(q.x,q.y,-.5)
			var n:=Vector3(q.y-p.y,p.x-q.x,.0).normalized()
			st.set_normal(n)
			for v in [a,b+Vector3.BACK,b,a,a+Vector3.BACK,b+Vector3.BACK]:
				st.add_vertex(v)
		for side:float in [-1.,1.]:
			st.set_normal(Vector3.BACK*side)
			for i in idx.size():
				var k:=i if side<0. else i+2-2*(i%3)
				var pt:=outline[idx[k]]
				st.add_vertex(Vector3(pt.x,pt.y,.5*side))
		g.assets[kind]=st.commit()
	g._put(kind,finish,at,size,col,rot)

func bolt(g:Geo,x:float,y:float,z:float,d:float,hue:String,axis:=Vector3.ZERO) -> void:
	g.push(x,y,z,axis,Vector3.ONE*d)
	g.tube(.0,.0,.0,1.,.17,1.,GRAPHITE,M)
	g.gem(.0,.154,.0,.747,.26,.75,hue,M)
	g.pop()

func louvre(g:Geo,x:float,y:float,z:float,w:float,h:float,cols:int,frame:String,rot:=Vector3.ZERO) -> void:
	g.push(x,y,z,rot)
	g.box(0,0,0,w,h,.089,EBONY,M)
	for j in cols:
		var xp:=((j+.5)/cols-.5)*w
		g.box(xp,0,.052,.56*w/cols,h*.898,.074,frame,M,Vector3(0,-17.,0))
	g.pop()

func rope(g:Geo,p:Vector3,q:Vector3,dip:float,thickness:float,hue:String,finish:=M,steps:=13) -> void:
	g.wire(PackedVector3Array([p,p.lerp(q,.325)-Vector3.UP*dip*1.333,q.lerp(p,.325)-Vector3.UP*dip*1.333,q]),thickness,hue,finish,steps)
