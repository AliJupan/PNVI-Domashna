extends WorldEnvironment

# How thick the fog gets at 100% pollution
@export var max_fog_density: float = 0.15 
@export var toxic_color: Color = Color("2d3a22")

func _ready() -> void:
	# Connect to the signal in Game.gd
	Game.pollution_changed.connect(_on_pollution_updated)
	
	# Set initial state
	_on_pollution_updated(Game.pollution, Game.pollution_max)

func _on_pollution_updated(current: float, maximum: float) -> void:
	# Calculate the percentage of pollution (0.0 to 1.0)
	var ratio = current / maximum
	
	# Apply the ratio to the fog density
	# As ratio goes to 1.0, density goes to max_fog_density
	environment.fog_density = ratio * max_fog_density
	
	# Optional: Make the fog more "saturated" or darker as it increases
	environment.fog_light_color = toxic_color.lerp(Color.BLACK, ratio * 0.5)
