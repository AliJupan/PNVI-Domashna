extends Area3D

@export var hurt: AudioStream
@export var damage_interval: float = 1.0 # Plays every 1 second

var damage_timer: Timer

func _ready() -> void:
	# Create a timer through code
	damage_timer = Timer.new()
	add_child(damage_timer)
	damage_timer.wait_time = damage_interval
	damage_timer.timeout.connect(_on_damage_timer_timeout)

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		Game.set_in_cloud(true)
		_play_hurt_sequence()

func _on_body_exited(body: Node) -> void:
	if body.is_in_group("player"):
		Game.set_in_cloud(false)
		damage_timer.stop() # Stop the noise when they leave

func _play_hurt_sequence() -> void:
	# Play the sound immediately
	if hurt:
		Game.play_sfx(hurt)
	# Start the timer to play it again soon
	damage_timer.start()

func _on_damage_timer_timeout() -> void:
	if hurt:
		Game.play_sfx(hurt)
	# The timer will automatically repeat because we didn't set 'one_shot'
