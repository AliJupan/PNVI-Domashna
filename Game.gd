# Game.gd (Autoload)
extends Node
var sfx_player: AudioStreamPlayer

signal pollution_changed(value: float, max_value: float)
signal time_changed(seconds: float)
signal items_changed(collected: int, total: int)
signal game_over(win: bool)

var bgm_player: AudioStreamPlayer
@export var pollution_max: float = 100.0
@export var critical_threshold: float = 100.0
@export var base_pollution_rate: float = 3.0
@export var cloud_extra_rate: float = 10.0
@export var pollution_reduce_per_item: float = 6.0

var pollution: float = 0.0
var time_elapsed: float = 0.0
var total_items: int = 0
var collected_items: int = 0
var clouds_touching: int = 0
var ended: bool = false

func reset_counts() -> void:
	pollution = 0.0
	time_elapsed = 0.0
	collected_items = 0
	clouds_touching = 0
	ended = false

func scan_items() -> void:
	total_items = get_tree().get_nodes_in_group("polluting_item").size()
	emit_signal("items_changed", collected_items, total_items)
	emit_signal("pollution_changed", pollution, pollution_max)
	emit_signal("time_changed", time_elapsed)

func _process(delta: float) -> void:
	if ended:
		return

	time_elapsed += delta
	emit_signal("time_changed", time_elapsed)

	var rate := base_pollution_rate + clouds_touching * cloud_extra_rate
	pollution = clamp(pollution + rate * delta, 5, pollution_max)
	emit_signal("pollution_changed", pollution, pollution_max)
	
	if pollution >= critical_threshold:
		_end_game(false)

func collect_one_item() -> void:
	if ended:
		return
	collected_items += 1
	pollution = clamp(pollution - pollution_reduce_per_item, 0.0, pollution_max)
	emit_signal("items_changed", collected_items, total_items)
	emit_signal("pollution_changed", pollution, pollution_max)

func set_in_cloud(is_in: bool) -> void:
	if is_in:
		clouds_touching += 1
	else:
		clouds_touching = max(0, clouds_touching - 1)

func can_activate_station() -> bool:
	return collected_items >= total_items and total_items > 0

func activate_station() -> void:
	if ended:
		return
	if can_activate_station():
		_end_game(true)

func _end_game(win: bool) -> void:
	ended = true
	emit_signal("game_over", win)
	
	if win:
		play_sfx_from_path("res://assets/sounds/win.mp3")
	else:
		play_sfx_from_path("res://assets/sounds/lose.mp3")
	
func play_sfx(sound: AudioStream):
	if sound == null: return
	
	var temporary_player = AudioStreamPlayer.new()
	add_child(temporary_player)
	
	temporary_player.stream = sound
	temporary_player.pitch_scale = randf_range(0.9, 1.1) # Makes sounds less repetitive
	temporary_player.play()
	
	# This line automatically deletes the player when the sound ends
	temporary_player.finished.connect(temporary_player.queue_free)

# Helper function to play from a file path string
func play_sfx_from_path(path: String):
	var res = load(path)
	if res is AudioStream:
		play_sfx(res)
		
		
func _ready() -> void:
	# Existing sfx setup...
	sfx_player = AudioStreamPlayer.new()
	add_child(sfx_player)
	
	# New BGM setup
	bgm_player = AudioStreamPlayer.new()
	add_child(bgm_player)
	bgm_player.bus = "Master"
	
func play_music(path: String):
	var track = load(path)
	if track is AudioStream:
		bgm_player.stream = track
		bgm_player.play()
