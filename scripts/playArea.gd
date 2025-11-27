extends Node2D

@export var play_area_size := Vector2(425, 250) 
@export var debug_mode:bool

var play_area_min: Vector2
var play_area_max: Vector2

func _ready() -> void:
	var screen_size = get_viewport_rect().size
	var screen_center = screen_size / 2
	var screen_bottom = screen_size.y
	
	play_area_min = screen_center - play_area_size / 2
	play_area_max = screen_center + play_area_size / 2
	play_area_max.y = screen_bottom
	play_area_min.y = screen_bottom - play_area_size.y
	
