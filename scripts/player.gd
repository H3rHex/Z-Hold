extends Area2D
var can_move := false
var shoot_key_config: Dictionary

var shoot_audio := preload("res://assets/audio/player/pistol-shot.mp3")
@onready var animated_sprite = $AnimatedSprite2D
@onready var animation_player = $AnimationPlayer
@export var ui_live_image_animation_player: AnimationPlayer
@export var ui_live_value: Label

# =========== CUSTOM SIGNALS ===========
signal player_die

# =========== PLAYER SETTINGS ==========
@export_range(100, 1000, 50) var velocity: float = 250.0
@export var stop_distance: float = 10.0  # Distance to stop movement
@export var min_rotation_distance: float = 10.0
@export var live_points:int = 200
# ========== SHOOT SETTINGS ==============
@export var shoot_range: float = 800.0
@export var base_damage:float = 50.0
# debug
var debug_ray_start: Vector2
var debug_ray_end: Vector2
var debug_ray_visible: bool = false

var target_position: Vector2
var is_moving: bool = false

# ========== FUNCTIONS ===============
func _handle_movement(delta: float) -> void:
	if not is_moving:
		return
	
	var direction := target_position - global_position
	var distance := direction.length()
	
	# Use minimum distance to avoid jittering
	if distance < stop_distance:
		global_position = target_position
		is_moving = false
		return
	
	# Move the player
	var movement := direction.normalized() * velocity * delta
	global_position += movement
func _handle_rotation() -> void:
	var mouse_pos := get_global_mouse_position()
	var distance_to_mouse := global_position.distance_to(mouse_pos)
	
	# Only rotate if mouse is far enough
	if distance_to_mouse > min_rotation_distance:
		look_at(mouse_pos)
		rotation_degrees += 90
func _set_target(new_target: Vector2) -> void:
	target_position = new_target.clamp(PlayArea.play_area_min, PlayArea.play_area_max)
	is_moving = true
func take_damage(damage):
	live_points -= damage
	ui_live_value.text = str(live_points)
	ui_live_image_animation_player.play("ui_heart_hit")
	animation_player.play("player_hitted")
	if(live_points <= 0):
		player_die.emit()
func shoot():
	if !can_move: 
		return
	AudioManager.play_sound(shoot_audio, -18.0)
	var shoot_origin:=global_position
	var cursor_position=get_global_mouse_position()
	var direction = (cursor_position-shoot_origin).normalized()
	var destination = shoot_origin + direction * shoot_range
	
	# Engine Query
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(shoot_origin, destination)
	query.exclude = [self]
	query.collide_with_areas = true
	query.collision_mask = 0xFFFFFFFF
	var result = space_state.intersect_ray(query)
	if result:
		var collider = result["collider"]
		if collider.is_in_group("zombies"):
			collider._take_player_damage(base_damage)
	
	await get_tree().create_timer(0.1).timeout

func heal(heal_amount:int):
	self.live_points += heal_amount
	ui_live_value.text  = str(live_points)
# ========= EVENTS ==========
func _on_game_start():
	can_move = true
func _ready() -> void:
	SettingsManager.load_settings()
	shoot_key_config = SettingsManager.get_shoot_key()
	global_position = (PlayArea.play_area_min + PlayArea.play_area_max) / 2
	# Initialize target position
	target_position = global_position
	# Initialize live ui
	ui_live_value.text = str(live_points)
func _process(delta: float) -> void:
	if(!can_move): return
	if(is_moving):animated_sprite.play("run")
	else: animated_sprite.play("idle")
	_handle_movement(delta)
	_handle_rotation()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT:
			_set_target(get_global_mouse_position())

	if shoot_key_config.get("type") == "keyboard":
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode == shoot_key_config.get("keycode"):
				shoot()
				
	elif shoot_key_config.get("type") == "mouse":
		if event is InputEventMouseButton and event.pressed:
			if event.button_index == shoot_key_config.get("mouse_button"):
				shoot()
		
