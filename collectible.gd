@tool
extends Area3D

@export var model_scene: PackedScene:
	set(v):
		model_scene = v
		_refresh_model()

@export var model_scale: Vector3 = Vector3.ONE
@export var model_rotation_deg: Vector3 = Vector3.ZERO
@export var model_offset: Vector3 = Vector3.ZERO

@onready var visual: Node3D = $Visual

@export var pickup: AudioStream

func _ready() -> void:
	# IMPORTANT: Add the item to the group so Game.gd can find it
	add_to_group("polluting_item")
	
	if Engine.is_editor_hint():
		_refresh_model()
		return

	# Gameplay logic only below this line
	monitoring = true
	monitorable = true
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

	_refresh_model()

func _refresh_model() -> void:
	if visual == null: return

	for c in visual.get_children():
		c.queue_free()

	if model_scene == null: return

	var inst: Node = model_scene.instantiate()
	visual.add_child(inst)

	if inst is Node3D:
		inst.position = model_offset
		inst.rotation_degrees = model_rotation_deg
		inst.scale = model_scale

	if Engine.is_editor_hint():
		inst.owner = get_tree().edited_scene_root

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") or body.name == "Player":
		
		if pickup:
			Game.play_sfx(pickup)
		
		Game.collect_one_item()
		
		# Hide it so it looks gone, but wait a tiny bit before deleting
		# This ensures the 'Game' script has time to process the sound request
		visual.hide()
		set_deferred("monitoring", false) # Disable collisions
		await get_tree().create_timer(0.1).timeout 
		queue_free()
