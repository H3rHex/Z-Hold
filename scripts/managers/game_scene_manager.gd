extends Node2D

@onready var start_wait := $"UI-UX/StartWait"
@onready var start_label := $"UI-UX/StartWait/StartLabel"
@onready var start_timer := $"UI-UX/StartWait/StartLabel/Timer" 
@onready var time_label := $"UI-UX/GameTimer"
@onready var background_streamer := $BackgroundStreamer

var game_time: = 0.0
var game_running: bool = false

var wait_time := 3

func _ready():
	start_wait.visible = true
	start_label.text = str(wait_time)
	time_label.text = "00:00:00"
	var cursor_image = load("res://assets/ui/ui_cursor.webp")
	Input.set_custom_mouse_cursor(cursor_image)

func _process(delta: float) -> void:
	if game_running:
		game_time += delta
		Global.global_game_time = game_time
		time_label.text = get_time_formatted()

func get_time_formatted() -> String:
	var total_seconds = int(game_time)
	var hours = total_seconds / 3600
	var minutes = (total_seconds % 3600) / 60
	var seconds = total_seconds % 60
	var millis = int((game_time - total_seconds) * 100)

	if hours > 0:
		return "%02d:%02d:%02d" % [hours, minutes, seconds]
	else:
		return "%02d:%02d:%02d" % [minutes, seconds,millis]

func _on_timer_timeout() -> void:
	wait_time -= 1
	
	if wait_time > 0:
		start_label.text = str(wait_time)
	else:
		start_timer.stop() 
		start_wait.queue_free()
		game_running = true
		get_tree().call_group("game_listeners", "_on_game_start")
		background_streamer.play()

func _on_player_player_die() -> void:
	Global.set_new_time()
	get_tree(). paused = true
	call_deferred("_change_to_dead_scene")

func _change_to_dead_scene() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scene/dead_scene.tscn")
