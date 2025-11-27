extends Area2D
class_name Zombie

@export_group("Identification")
@export var zombie_id: String = "character_zombie_base":
	set(value):
		zombie_id = value
	get: return zombie_id
@export_group("Stats")
@export_range(1.0, 10000.0, 1.0) var health: int = 100:
	set(value):
		health = value
	get: return health
@export_range(0.0, 1000.0, 1.0) var move_speed: float = 100.0:
	set(value):
		move_speed = value
	get: return move_speed
@export_range(0.0, 1000.0, 0.1) var damage: int = 20:
	set(value):
		damage = value
	get: return damage
#========OTHER========#
@export var target:Node2D = null :
	set(value):
		target = value
	get: return target
@onready var animated_sprite = $AnimatedSprite2D
@onready var _parent = self.get_parent()
var bite_audio = preload("res://assets/audio/zombies/zombie-bite.mp3")
var die_audio = preload("res://assets/audio/zombies/zombie_die.wav")
#=======SIGNALS=======#
signal hit_player(damage)
signal die()

func _handle_movement(delta: float) -> void:
	var direction := target.global_position - global_position
	var distance := direction.length()
	
	# Use minimum distance to avoid jittering
	if distance < 0:
		return
	
	# Move the player
	var movement := direction.normalized() * move_speed * delta
	global_position += movement
	_update_look_at(direction)
func _update_look_at(direction: Vector2) -> void:
	var angle = direction.angle()
	rotation = angle + deg_to_rad(-90)  # +90° si tu sprite mira hacia arriba por defecto
func _die() -> void:
	AudioManager.play_sound(die_audio, -10.0)
	die.emit()
	queue_free()
func _attack_target() -> void:
	AudioManager.play_sound(bite_audio)
	hit_player.emit(damage)
	if(target.has_method("take_damage")):
		target.take_damage(damage)
	_die()
func _take_player_damage(damage_recibed) -> void:
	modulate = Color(1.0, 0.498, 0.468, 1.0)
	await get_tree().create_timer(0.1).timeout
	modulate = Color.WHITE
	self.health -= damage_recibed
	if(health <= 0) : _die()
	#("Zombie - Hitted; Health: ", self.health)

func _ready():
	animated_sprite.play(zombie_id)

func _process(delta: float) -> void:
	if(target == null):
		return
	if(health <= 0):
		_die()
	_handle_movement(delta)
	
func _on_area_entered(area: Area2D) -> void:
	if(area == target):
		_attack_target()
