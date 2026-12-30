extends RefCounted
## Small mesh builder for the toy cast. Each articulated piece becomes one draw.
## Dimensions and positions are in metres. Vertex alpha encodes luminous paint.

var _v := PackedVector3Array()
var _n := PackedVector3Array()
var _c := PackedColorArray()
var _i := PackedInt32Array()

func bake() -> ArrayMesh:
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = _v
	arr[Mesh.ARRAY_NORMAL] = _n
	arr[Mesh.ARRAY_COLOR] = _c
	arr[Mesh.ARRAY_INDEX] = _i
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	return mesh

func _point(p:Vector3, normal:Vector3, c:Color) -> void:
	_v.append(p)
	_n.append(normal)
	_c.append(c)

func face(points:Array, c:Color, normal:Vector3) -> void:
	var k := _v.size()
	var clockwise: bool = (points[1]-points[0]).cross(points[2]-points[0]).dot(normal) < 0.0
	for p in points:
		_point(p, normal, c)
	for j in range(1, points.size()-1):
		_i.append(k)
		_i.append(k+j if clockwise else k+j+1)
		_i.append(k+j+1 if clockwise else k+j)

func box(p:Vector3, size:Vector3, c:Color, bevel:float=0, e:Vector3=Vector3.ZERO) -> void:
	var h := size*.5
	var b := minf(minf(h.x,minf(h.y,h.z))*.94,bevel)
	var t := Basis.from_euler(e)
	for axis in 3:
		var j := (axis+1)%3
		var k := (axis+2)%3
		var a := t[axis]*h[axis]
		var u := t[j]*(h[j]-b)
		var v := t[k]*(h[k]-b)
		for s in [-1.,1.]:
			var o:Vector3 = p+a*s
			face([o-u-v,o-u+v,o+u+v,o+u-v], c, t[axis]*s)
		if b == 0:
			continue
		var d := t[axis]*(h[axis]-b)
		for s in [-1.,1.]:
			for r in [-1.,1.]:
				var o:Vector3 = p+u*s+v*r
				var u1:Vector3 = t[j]*s
				var v1:Vector3 = t[k]*r
				face([o-d+u1*b,o-d+v1*b,o+d+v1*b,o+d+u1*b],c,(u1+v1).normalized())
				if axis == 0:
					for q in [-1.,1.]:
						var w1:Vector3 = t[axis]*q
						var tip:Vector3 = o+d*q
						face([tip+u1*b,tip+v1*b,tip+w1*b],c,(w1+u1+v1).normalized())

func _signed(x:float, power:float) -> float:
	return signf(x)*pow(absf(x),power)

## Rows [y,x radius,z radius,optional x offset,z offset] from bottom to top.
func loft(p:Vector3, rows:Array, c:Color, e:Vector3=Vector3.ZERO, power:float=.9, sides:int=12) -> void:
	_build(p,rows,c,Basis.from_euler(e),power,sides)

func _build(p:Vector3, rows:Array, c:Color, t:Basis, power:float, sides:int) -> void:
	var rings := PackedVector3Array()
	var bottom := []
	var top := []
	for j in sides:
		var a := TAU*j/sides
		rings.append(Vector3(_signed(cos(a),power),0,_signed(sin(a),power)))
	var start := _v.size()
	for k in rows.size():
		var row:Array = rows[k]
		var center := Vector3(row[3] if row.size()>3 else 0,row[0],row[4] if row.size()>4 else 0)
		var radius := Vector3(row[1],0,row[2])
		for j in sides:
			var v := p+t*(center+radius*rings[j])
			_point(v,Vector3.ZERO,c)
			if k==0:
				bottom.append(v)
			if k==rows.size()-1:
				top.append(v)
	for k in rows.size():
		var first := start+k*sides
		for j in sides:
			var ia := first+j
			var ib := first+(j+1)%sides
			var tangent := (_v[ib]-_v[ia]).normalized()+(_v[ia]-_v[first+(j+sides-1)%sides]).normalized()
			var vertical := Vector3.ZERO
			if k>0:
				vertical += (_v[ia]-_v[ia-sides]).normalized()
				_i.append(ia-sides)
				_i.append(ib-sides)
				_i.append(ia)
				_i.append(ia)
				_i.append(ib-sides)
				_i.append(ib)
			if k<rows.size()-1:
				vertical += (_v[ia+sides]-_v[ia]).normalized()
			_n[ia] = vertical.cross(tangent).normalized()
	face(bottom,c,-t.y)
	face(top,c,t.y)

func oval(p:Vector3, radius:Vector3, c:Color, e:Vector3=Vector3.ZERO, power:float=.86, sides:int=12) -> void:
	var rows := []
	var steps := maxi(4,sides/2)
	for j in steps+1:
		var a := (float(j)/steps-.5)*(PI-.08)
		var w := _signed(cos(a),power)
		rows.append([radius.y*_signed(sin(a),power),radius.x*w,radius.z*w])
	loft(p,rows,c,e,power,sides)

func rod(a:Vector3, b:Vector3, r:float, c:Color, r2:float=-1., sides:int=8) -> void:
	var rad := r if r2<0 else maxf(.001,r2)
	var t := Basis(Quaternion(Vector3.UP,(b-a).normalized()))
	_build(a,[[0.,r,r],[a.distance_to(b),rad,rad]],c,t,1.,sides)

func cord(points:Array, r:float, c:Color) -> void:
	for j in points.size()-1:
		rod(points[j],points[j+1],r,c)
		if j>0:
			oval(points[j],Vector3.ONE*r,c,Vector3.ZERO,1.,8)

func loop(p:Vector3, major:float, minor:float, c:Color, e:Vector3=Vector3.ZERO, sides:int=16) -> void:
	var t := Basis.from_euler(e)
	var start := _v.size()
	for j in sides:
		var angle := TAU*j/sides
		var d := t*Vector3(cos(angle),0,sin(angle))
		for k in 8:
			var a := TAU*k/8
			var n := d*cos(a)+t.y*sin(a)
			_point(p+d*major+n*minor,n,c)
	for j in sides:
		for k in 8:
			var a := start+j*8
			var b := start+((j+1)%sides)*8
			var m := (k+1)%8
			_i.append(a+k)
			_i.append(b+k)
			_i.append(a+m)
			_i.append(a+m)
			_i.append(b+k)
			_i.append(b+m)
