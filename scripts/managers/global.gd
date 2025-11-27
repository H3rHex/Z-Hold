extends Node
#========== GAME STATE ===========
var global_game_time:float
#========== SAVE PATHS ==============
var game_data_save_path = "user://game_data.dat"
#============ GAME DATA ============
var game_data := {
	"max_time_survived": 0.0,
	"last_time_survived": 0.0
}

func save_game():
	var save_file = FileAccess.open(game_data_save_path, FileAccess.WRITE)
	if save_file:
		save_file.store_var(game_data)
		save_file.close()

func load_data():
	if FileAccess.file_exists(game_data_save_path):
		var save_file = FileAccess.open(game_data_save_path, FileAccess.READ)
		if save_file:
			var loaded_data = save_file.get_var()
			save_file.close()
			if loaded_data is Dictionary:
				game_data = loaded_data
			else:
				print("Corrupt File")
		else:
			print("Error loading game data")
			return # Load default data
func set_new_time():
	game_data["last_time_survived"] = global_game_time
	if global_game_time > game_data["max_time_survived"]:
		game_data["max_time_survived"] = global_game_time
		#print("New Record")
	save_game()
	
func get_max_time() -> float:
	return game_data.get("max_time_survived", 0.0)

func get_last_time() -> float:
	return game_data.get("last_time_survived", 0.0)

func _ready():
	load_data()
	global_game_time = 0.0
