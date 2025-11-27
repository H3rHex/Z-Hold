extends Node2D
@onready var player := $"../Player"
@onready var timer := $Timer

# ============ SPAWN MANAGMENT ============
var spawner_active:bool = false
@export var spawner:bool = true
var zombie_scene := preload("res://nodes/Zombie.tscn")

# ============= SPAWN SETTINGS ============
var difficulty := 0.0
@export var difficulty_factor := 0.05  # How fast difficulty ramps up (logarithmic factor)
@export var difficulty_multiplier := 5.0  # Final scale of difficulty
@export var max_pack_generation:int = 3
@export var spawn_interval:= 5.0
@export var min_spawn_interval := 0.8  # Minimum spawn interval (cap)
@export var margin: float = 200.0

# ============== ZOMBIE IN SCENE =========
@export var min_scene_zombies:int = 1
@export var max_scene_zombies:int = 5
@export var max_zombie_cap:int = 25  # Maximum zombies allowed (performance cap)
var current_scene_zombies:int

# ============= DIFFICULTY SCALING FACTORS ============
@export_group("Difficulty Multipliers")
@export var speed_scale_factor := 0.008 
@export var damage_scale_factor := 0.003  
@export var zombies_per_difficulty := 8.0
@export var interval_scale_factor := 0.08 

# ============= STAT CAPS ============
@export_group("Stat Caps")
@export var max_speed_multiplier := 2.5  # Maximum 150% speed increase
@export var max_health_multiplier := 3.0  # Maximum 200% health increase
@export var max_damage_multiplier := 2.0  # Maximum 100% damage increase

# ============= BASE VALUES (stored at start) ============
var base_spawn_interval: float
var base_max_zombies: int
var base_max_pack: int

# =========== ZOMBIE TYPES ==========
@export_category("ZOMBIE TYPES")
@export var ZOMBIE_TYPES = {
	"character_zombie_base": {
		"weight": 1.0,
		"max_simultaneous": 999,
		"stats": {
			"move_speed": 200.0,
			"health": 100,
			"damage": 40
		}
	},
	"character_zombie_fat": {
		"weight": 0.2,
		"max_simultaneous": 70,
		"stats": {
			"move_speed": 100.0,
			"health": 200,
			"damage": 80.0
		}
	},
	"character_zombie_fast": {
		"weight": 0.4,
		"max_simultaneous": 50,
		"stats": {
			"move_speed": 300.0,
			"health": 25.0,
			"damage": 20.0
		}
	}
}
var total_weight:float = 0.0

# ========== SPAWN AREA ===============
var screen_size: Vector2
var spawn_area_min: Vector2
var spawn_area_max: Vector2

# ============ SPAWN FUNCTIONS ================
func get_zombie_type() -> String:
	if total_weight <= 0.0:
		return ZOMBIE_TYPES.keys().pick_random()
	
	var r := randf() * total_weight
	
	# Loop for getting a zombie --> When acc >= r zombie is selected
	var acc := 0.0
	for zombie_id in ZOMBIE_TYPES.keys():
		var type_data = ZOMBIE_TYPES[zombie_id]
		acc += type_data.get("weight", 0.0)
		if r <= acc:
			return zombie_id
	
	# Fallback (shouldn't reach here)
	return ZOMBIE_TYPES.keys().back()

func get_spawn_pos() -> Vector2:
	var side = randi() % 3
	var spawn_pos: Vector2
	
	match side:
		0:  # Top
			spawn_pos = Vector2(
				randf_range(0, screen_size.x),
				randf_range(0, spawn_area_min.y)
			)
		1:  # Right
			spawn_pos = Vector2(
				randf_range(spawn_area_max.x, screen_size.x),
				randf_range(0, screen_size.y)
			)
		2:  # Left
			spawn_pos = Vector2(
				randf_range(0, spawn_area_min.x),
				randf_range(0, screen_size.y)
			)
	
	return spawn_pos

func spawn_zombie(_zposition: Vector2, zombie_id: String):
	var z: Zombie = zombie_scene.instantiate()
	z.zombie_id = zombie_id
	z.target = player
	
	# Set base stats and apply difficulty scaling
	if ZOMBIE_TYPES.has(zombie_id):
		var type_data = ZOMBIE_TYPES[zombie_id]
		var s = type_data.get("stats", {})
		
		# Calculate difficulty multipliers (only for speed and damage)
		var speed_mult = min(max_speed_multiplier, 1.0 + difficulty * speed_scale_factor)
		var damage_mult = min(max_damage_multiplier, 1.0 + difficulty * damage_scale_factor)
		
		# Apply scaled stats
		z.move_speed = s.get("move_speed", z.move_speed) * speed_mult
		z.health = int(s.get("health"))
		z.damage = int(s.get("damage", z.damage) * damage_mult)
	
	z.die.connect(_on_zombie_die)
	add_child(z)
	z.global_position = _zposition

func update_difficulty_effects() -> void:
	# Update spawn interval (inverse - higher difficulty = faster spawns)
	var new_interval = base_spawn_interval / (1.0 + difficulty * interval_scale_factor)
	timer.wait_time = max(min_spawn_interval, new_interval)
	
	# Update max zombies in scene (stepped increase)
	var additional_zombies = int(difficulty / zombies_per_difficulty)
	max_scene_zombies = min(max_zombie_cap, base_max_zombies + additional_zombies)
	
	# Update pack size (stepped increase every 10 difficulty points)
	max_pack_generation = min(10, base_max_pack + int(difficulty / 10.0))

func attemt_to_spawn() -> void:
	if !spawner_active or !spawner:
		return
	if current_scene_zombies >= max_scene_zombies:
		return
	
	var available_slots = max_scene_zombies - current_scene_zombies
	var zombies_to_spawn = min(randi_range(1, max_pack_generation), available_slots)
	
	for i in zombies_to_spawn:
		spawn_zombie(get_spawn_pos(), get_zombie_type())
		current_scene_zombies += 1

func _ready() -> void:
	# Store base values for difficulty scaling
	base_spawn_interval = spawn_interval
	base_max_zombies = max_scene_zombies
	base_max_pack = max_pack_generation
	
	# Calculate spawn area rect
	screen_size = get_viewport_rect().size
	spawn_area_min = PlayArea.play_area_min - Vector2(margin, margin)
	spawn_area_max = PlayArea.play_area_max + Vector2(margin, margin)
	
	spawn_area_min = spawn_area_min.clamp(Vector2.ZERO, screen_size)
	spawn_area_max = spawn_area_max.clamp(Vector2.ZERO, screen_size)
	
	# Set total weight for zombie type selection
	for zombie_id in ZOMBIE_TYPES.keys():
		var type_data = ZOMBIE_TYPES[zombie_id]
		total_weight += type_data.get("weight", 0.0)
	
	timer.wait_time = spawn_interval

func _process(_delta: float) -> void:
	if !spawner_active or !spawner:
		return
	
	# Ensure minimum zombies in scene
	if current_scene_zombies < min_scene_zombies:
		attemt_to_spawn()
	
	# Calculate logarithmic difficulty based on game time
	# Formula: difficulty = log(1 + time * factor) * multiplier
	difficulty = log(1.0 + Global.global_game_time * difficulty_factor) * difficulty_multiplier
	
	# Apply difficulty effects to spawn parameters
	update_difficulty_effects()

func _on_timer_timeout() -> void:
	attemt_to_spawn()

func _on_zombie_die():
	current_scene_zombies -= 1

func _on_game_start():
	spawner_active = true
	await get_tree().create_timer(0.8).timeout
	timer.start()
	attemt_to_spawn()
