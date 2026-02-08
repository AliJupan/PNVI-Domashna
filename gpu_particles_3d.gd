extends GPUParticles3D

func _ready() -> void:
	Game.pollution_changed.connect(_on_pollution_updated)

func _on_pollution_updated(current: float, maximum: float) -> void:
	var ratio = current / maximum
	# Increase the amount of smoke based on pollution
	# Note: amount is an int, so we cast it
	amount = int(lerp(50, 500, ratio)) 
	
	# If you want the cloud to physically get bigger:
	process_material.emission_box_extents = Vector3(1, 1, 1) * (1.0 + ratio * 10.0)
