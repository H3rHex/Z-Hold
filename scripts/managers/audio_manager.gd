extends Node
# AudioManager (autoload)
@export var default_bus: String = "SFX"
var _pool: Array = []

func _ready() -> void:
	for i in range(4):
		_pool.append(_create_player())

# Create a new AudioStreamPlayer at root node
func _create_player() -> AudioStreamPlayer2D:
	var p := AudioStreamPlayer2D.new()
	p.bus = default_bus
	p.autoplay = false
	p.stream = null
	add_child(p)
	return p

 # Return a AudioPlayer
func _get_player() -> AudioStreamPlayer2D:
	if _pool.size() > 0:
		return _pool.pop_back()
	else:
		return _create_player()

func _recycle_player_async(p: AudioStreamPlayer2D) -> void:
	await p.finished
	if is_instance_valid(p):
		p.stop()
		p.stream = null
		_pool.append(p)

func play_sound_at(stream: AudioStream, pos: Vector2 = Vector2.ZERO, volume_db: float = 0.0, loop: bool = false) -> AudioStreamPlayer2D:
	if not stream:
		return null
	var p := _get_player()
	p.stream = stream
	p.global_position = pos
	p.volume_db = volume_db
	p.play()
	if not loop:
		_recycle_player_async(p)
	return p

func play_sound(stream: AudioStream, volume_db: float = 0.0, loop: bool = false) -> AudioStreamPlayer:
	if not stream:
		return null
	var p := AudioStreamPlayer.new()
	p.bus = default_bus
	add_child(p)
	p.stream = stream
	p.volume_db = volume_db
	p.play()
	if not loop:
		await p.finished
		if is_instance_valid(p):
			p.stop()
			p.queue_free()
		return null
	else:
		return p

func stop_all() -> void:
	for child in get_children():
		if child is AudioStreamPlayer2D or child is AudioStreamPlayer:
			child.stop()
