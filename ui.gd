extends CanvasLayer

@onready var hint_label: Label = $Control/HintLabel
@onready var pollution_bar: ProgressBar = $Control/PollutionBar
@onready var time_label: Label = $Control/TimeLabel
@onready var items_label: Label = $Control/ItemsLabel
@onready var end_panel: Panel = $Control/EndPanel
@onready var end_text: Label = $Control/EndPanel/EndText
@onready var retry_btn: Button = $Control/EndPanel/RetryButton
@onready var quit_btn: Button = $Control/EndPanel/QuitButton


var hint_timer := 0.0

func _ready() -> void:
	add_to_group("ui")

	Game.pollution_changed.connect(_on_pollution_changed)
	Game.time_changed.connect(_on_time_changed)
	Game.items_changed.connect(_on_items_changed)
	Game.game_over.connect(_on_game_over)

	end_panel.visible = false
	hint_label.text = ""

	retry_btn.pressed.connect(func(): get_tree().reload_current_scene())
	quit_btn.pressed.connect(func(): get_tree().quit())

func _process(delta: float) -> void:
	if hint_timer > 0.0:
		hint_timer -= delta
		if hint_timer <= 0.0:
			hint_label.text = ""

func show_hint(msg: String, seconds: float = 2.0) -> void:
	hint_label.text = msg
	hint_timer = seconds

func _on_pollution_changed(v: float, max_v: float) -> void:
	pollution_bar.max_value = max_v
	pollution_bar.value = v

func _on_time_changed(sec: float) -> void:
	var s := int(sec)
	var mm := int(s / 60.0)   # 60.0 -> float division, па int()
	var ss := s % 60
	time_label.text = "Време: %02d:%02d" % [mm, ss]

func _on_items_changed(collected: int, total: int) -> void:
	items_label.text = "Собрано: %d / %d" % [collected, total]
	if collected == total and total > 0:
		show_hint("Сега оди до станицата и притисни E!", 3.0)

func _on_game_over(win: bool) -> void:
	end_panel.visible = true
	end_text.text = "Езерото е спасено!" if win else "Преголемо загадување! Обидете се повторно."
