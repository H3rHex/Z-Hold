extends Node2D
var game_scene := preload("res://scene/game_scene.tscn")
var game_menu := preload("res://scene/main_menu_scene.tscn")

@onready var animation_player := $UI/AnimationPlayer
@onready var time_survived_value :=  $UI/TimeSurvivedValue
@onready var max_time_value := $UI/MaxTimeSurvivedValue

var last_time: float
var max_time: float

func get_time_formatted(time: float) -> String:
	var total_seconds = int(time)
	var hours = total_seconds / 3600
	var minutes = (total_seconds % 3600) / 60
	var seconds = total_seconds % 60
	var millis = int((time - total_seconds) * 100)
	
	if hours > 0:
		return "%02d:%02d:%02d" % [hours, minutes, seconds]
	else:
		return "%02d:%02d.%02d" % [minutes, seconds, millis]

func _ready() -> void:
	last_time = Global.get_last_time()
	max_time = Global.get_max_time()
	# SET TEXT IN LABELS
	time_survived_value.text = "Last Time\n" + get_time_formatted(last_time)
	max_time_value.text = "Max Time\n" + get_time_formatted(max_time)
	
	animation_player.play("dead_scene")

func _on_re_play_button_pressed() -> void:
	get_tree().change_scene_to_packed(game_scene)


func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_packed(game_menu)
