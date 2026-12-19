extends RefCounted
class_name MeshGenerator

# Создаёт мягкую выпуклую подушку со скруглёнными краями через SurfaceTool
static func make_pillow(size: Vector3, bulge: float = 0.28, seg_x: int = 8, seg_z: int = 8) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hx := size.x * 0.5
	var hy := size.y * 0.5
	var hz := size.z * 0.5

	for side in [-1.0, 1.0]:
		for iz in range(seg_z):
			for ix in range(seg_x):
				var u0 := float(ix) / seg_x
				var u1 := float(ix + 1) / seg_x
				var v0 := float(iz) / seg_z
				var v1 := float(iz + 1) / seg_z
				var p00 := _pillow_pt(u0, v0, hx, hy, hz, bulge, side)
				var p10 := _pillow_pt(u1, v0, hx, hy, hz, bulge, side)
				var p11 := _pillow_pt(u1, v1, hx, hy, hz, bulge, side)
				var p01 := _pillow_pt(u0, v1, hx, hy, hz, bulge, side)
				if side > 0.0:
					_tri(st, p00, p10, p11, Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1))
					_tri(st, p00, p11, p01, Vector2(u0, v0), Vector2(u1, v1), Vector2(u0, v1))
				else:
					_tri(st, p00, p11, p10, Vector2(u0, v0), Vector2(u1, v1), Vector2(u1, v0))
					_tri(st, p00, p01, p11, Vector2(u0, v0), Vector2(u0, v1), Vector2(u1, v1))
	st.generate_normals()
	return st.commit()

static func _pillow_pt(u: float, v: float, hx: float, hy: float, hz: float, bulge: float, side: float) -> Vector3:
	var x := (u * 2.0 - 1.0) * hx
	var z := (v * 2.0 - 1.0) * hz
	var dome := sin(u * PI) * sin(v * PI)
	var y := side * (hy * (0.25 + 0.75 * dome) + bulge * hy * dome)
	return Vector3(x, y, z)

static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, uva: Vector2, uvb: Vector2, uvc: Vector2) -> void:
	st.set_uv(uva); st.add_vertex(a)
	st.set_uv(uvb); st.add_vertex(b)
	st.set_uv(uvc); st.add_vertex(c)
