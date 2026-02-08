extends Node3D

@export var bgm: AudioStream

func _ready() -> void:
	Game.reset_counts()
	Game.play_sfx(bgm)
	Game.scan_items()
