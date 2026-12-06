extends Node3D


var _p: CPUParticles3D


func _ready() -> void :
	_p = CPUParticles3D.new()
	_p.amount = 1500
	_p.lifetime = 0.95
	_p.preprocess = 1.0
	_p.local_coords = false
	_p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_p.emission_box_extents = Vector3(34.0, 0.2, 34.0)
	_p.direction = Vector3(0.12, -1.0, 0.04)
	_p.spread = 2.0
	_p.initial_velocity_min = 20.0
	_p.initial_velocity_max = 24.0
	_p.gravity = Vector3(0, -6, 0)
	var bm: = BoxMesh.new()
	bm.size = Vector3(0.012, 0.55, 0.012)
	var mat: = StandardMaterial3D.new()
	mat.albedo_color = Color(0.78, 0.88, 1.0, 0.55)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bm.material = mat
	_p.mesh = bm
	_p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_p.emitting = false
	add_child(_p)


func update(target: Vector3, on: bool) -> void :
	if _p == null:
		return
	_p.global_position = target + Vector3(0, 13.0, 0)
	if _p.emitting != on:
		_p.emitting = on
