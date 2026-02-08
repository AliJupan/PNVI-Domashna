extends MeshInstance3D

@export var clean_color: Color = Color(0.05, 0.35, 0.30, 1.0)
@export var dirty_color: Color = Color(0.12, 0.18, 0.08, 1.0)

var mat: StandardMaterial3D

func _ready() -> void:
	if material_override is StandardMaterial3D:
		mat = (material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
		material_override = mat
	else:
		mat = StandardMaterial3D.new()
		material_override = mat

	_update_water()
	Game.pollution_changed.connect(_on_pollution_changed)

func _on_pollution_changed(_v: float, _max: float) -> void:
	_update_water()

func _update_water() -> void:
	if mat == null:
		return

	var t: float = 0.0
	if Game.pollution_max > 0.0:
		t = clampf(Game.pollution / Game.pollution_max, 0.0, 1.0)

	mat.albedo_color = clean_color.lerp(dirty_color, t)
	mat.roughness = lerpf(0.05, 0.25, t)
