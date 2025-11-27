extends Area2D
@export var heal_amount = 20
@onready var animation_player = $AnimationPlayer
@onready var timer = $Timer

func _ready() -> void:
	animation_player.play("power_up")
	var warning_timer = Timer.new()
	add_child(warning_timer)
	warning_timer.one_shot = true
	warning_timer.timeout.connect(_start_disappear_animation)
	warning_timer.start(timer.wait_time - 2.5)
	
func _start_disappear_animation():
	animation_player.play("power_up_disappear")

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("player"):
		apply_effect(area)

func _on_timer_timeout() -> void:
	#print("Destroying ", self)
	self.queue_free() # Auto desrtoy
	
func apply_effect(player_node: Area2D):
	if player_node.has_method("heal"):
		player_node.heal(heal_amount)
		queue_free()
