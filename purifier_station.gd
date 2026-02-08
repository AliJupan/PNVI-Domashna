extends Area3D

var player_inside := false

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		player_inside = true
		get_tree().call_group("ui", "show_hint", "Притисни E за прочистување")

func _on_body_exited(body: Node) -> void:
	if body.is_in_group("player"):
		player_inside = false

func _physics_process(_delta: float) -> void:
	if player_inside and Input.is_action_just_pressed("interact"):
		if Game.can_activate_station():
			Game.activate_station()
		else:
			get_tree().call_group("ui", "show_hint", "Собери ги сите предмети прво!")
