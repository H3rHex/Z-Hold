extends Node2D
var spawn_timer: Timer 
var can_spawn:bool

# ======== POWER UP LIVE =========
var power_up = preload("res://nodes/power_up_live.tscn")
@export_group("PowerUp Spawning")
@export var spawn_interval: float = 1.0
@export var success_chance: float = 0.2 # 20% of probability 
@export var max_powerups: int = 3  

func _ready() -> void:
	# Add timer
	spawn_timer = Timer.new()
	spawn_timer.wait_time = spawn_interval
	spawn_timer.autostart = true
	spawn_timer.one_shot = false
	spawn_timer.timeout.connect(_on_spawn_power_up_timer_timeout)
	add_child(spawn_timer)

	# POWER UP GENERATION
func _on_spawn_power_up_timer_timeout() -> void:
	if get_tree().get_nodes_in_group("powerups").size() >= max_powerups:
		return
		
	if randf() <= success_chance:
		spawn_powerup()

func spawn_powerup():
	var instance = power_up.instantiate()
	var random_x = randf_range(PlayArea.play_area_min.x, PlayArea.play_area_max.x)
	var random_y = randf_range(PlayArea.play_area_min.y, PlayArea.play_area_max.y)
	add_child(instance)
	instance.global_position = Vector2(random_x, random_y)
	#print("PowerUp ", instance, instance.global_position)
	#print("Z-Index: ", instance.get_z_index())
	
func _on_game_start():
	can_spawn = true
	#print("Spawn: ", can_spawn)
