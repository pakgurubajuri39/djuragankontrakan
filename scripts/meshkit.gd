extends RefCounted


var _sts: Dictionary = {}
var _order: Array = []


func _st(m: Material) -> SurfaceTool:
	if not _sts.has(m):
		var s: = SurfaceTool.new()
		s.begin(Mesh.PRIMITIVE_TRIANGLES)
		_sts[m] = s
		_order.append(m)
	return _sts[m]


func prim(m: Material, p: PrimitiveMesh, xf: Transform3D, col: Color = Color.WHITE) -> void :
	var arr: = p.get_mesh_arrays()
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var uv: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	var st: = _st(m)
	var nb: = xf.basis.inverse().transposed()
	st.set_color(col)
	var count: = idx.size() if idx.size() > 0 else v.size()
	for k in count:
		var i: = idx[k] if idx.size() > 0 else k
		st.set_normal((nb * n[i]).normalized())
		st.set_uv(uv[i])
		st.add_vertex(xf * v[i])


func box(m: Material, center: Vector3, size: Vector3, col: Color = Color.WHITE, rot: Basis = Basis.IDENTITY) -> void :
	var b: = BoxMesh.new()
	b.size = size
	prim(m, b, Transform3D(rot, center), col)


func cyl(m: Material, center: Vector3, r_top: float, r_bot: float, h: float, col: Color = Color.WHITE, seg: int = 10, rot: Basis = Basis.IDENTITY) -> void :
	var c: = CylinderMesh.new()
	c.top_radius = r_top
	c.bottom_radius = r_bot
	c.height = h
	c.radial_segments = seg
	c.rings = 1
	prim(m, c, Transform3D(rot, center), col)


func sph(m: Material, center: Vector3, radii: Vector3, col: Color = Color.WHITE, seg: int = 10, rings: int = 6, rot: Basis = Basis.IDENTITY) -> void :
	var s: = SphereMesh.new()
	s.radius = 1.0
	s.height = 2.0
	s.radial_segments = seg
	s.rings = rings
	prim(m, s, Transform3D(rot * Basis.from_scale(radii), center), col)


func tri(m: Material, a: Vector3, b: Vector3, c: Vector3, col: Color = Color.WHITE) -> void :
	var st: = _st(m)
	var nrm: = (b - a).cross(c - a).normalized()
	st.set_color(col)
	st.set_normal(nrm)
	st.set_uv(Vector2(a.x, a.z))
	st.add_vertex(a)
	st.set_uv(Vector2(b.x, b.z))
	st.add_vertex(b)
	st.set_uv(Vector2(c.x, c.z))
	st.add_vertex(c)




func gable(roof: Material, wall: Material, base: Vector3, span: float, length: float, rise: float, over: float, thick: float, col: Color = Color.WHITE) -> void :
	var half: = span * 0.5
	var ang: = atan2(rise, half)
	var slope_len: = sqrt(half * half + rise * rise) + over
	var dirf: = Vector3(0, - sin(ang), cos(ang))
	var mid_f: = Vector3(0, rise * 0.5, half * 0.5) + dirf * (over * 0.5)
	box(roof, base + mid_f, Vector3(length + over * 2.0, thick, slope_len), col, Basis(Vector3.RIGHT, ang))
	var dirb: = Vector3(0, - sin(ang), - cos(ang))
	var mid_b: = Vector3(0, rise * 0.5, - half * 0.5) + dirb * (over * 0.5)
	box(roof, base + mid_b, Vector3(length + over * 2.0, thick, slope_len), col, Basis(Vector3.RIGHT, - ang))
	box(roof, base + Vector3(0, rise + thick * 0.4, 0), Vector3(length + over * 2.0 + 0.1, thick * 1.8, 0.28), col.darkened(0.25))
	if wall != null:
		for sx in [-1.0, 1.0]:
			var x: float = sx * length * 0.5
			var a: = base + Vector3(x, 0, half)
			var b: = base + Vector3(x, 0, - half)
			var c: = base + Vector3(x, rise, 0)
			if sx > 0:
				tri(wall, a, c, b)
			else:
				tri(wall, a, b, c)


func build() -> ArrayMesh:
	var mesh: = ArrayMesh.new()
	var si: = 0
	for m in _order:
		var st: SurfaceTool = _sts[m]
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays())
		mesh.surface_set_material(si, m)
		si += 1
	return mesh
