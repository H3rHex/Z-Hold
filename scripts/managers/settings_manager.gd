extends Node

# ========== SAVE PATHS ==============
var config_path = "user://settings.cfg"

# =========== SETTINGS DATA ==============
var settings := {
	"master_volume": 1.0, 
	"music_volume": 0.7,
	"sfx_volume": 0.8,
	"shoot_key": {
		"type": "keyboard",
		"keycode": KEY_Z,
		"mouse_button": MOUSE_BUTTON_RIGHT  # Can't be LEFT (reserved for aiming/UI)
	}
}

# =========== DEFAULT SETTINGS ==============
const DEFAULT_SETTINGS = {
	"master_volume": 1.0,
	"music_volume": 0.7,
	"sfx_volume": 0.8,
	"shoot_key": {
		"type": "keyboard",
		"keycode": KEY_Z,
		"mouse_button": MOUSE_BUTTON_RIGHT
	}
}

# ========================================
# INITIALIZATION
# ========================================

func _ready():
	load_settings()
	apply_audio_settings()

# ========================================
# SETTINGS SAVE/LOAD
# ========================================

func save_settings():
	var config = ConfigFile.new()
	
	# Save audio settings
	config.set_value("audio", "master_volume", settings["master_volume"])
	config.set_value("audio", "music_volume", settings["music_volume"])
	config.set_value("audio", "sfx_volume", settings["sfx_volume"])
	
	# Save shoot_key settings
	config.set_value("shoot_key", "type", settings["shoot_key"]["type"])
	config.set_value("shoot_key", "keycode", settings["shoot_key"]["keycode"])
	config.set_value("shoot_key", "mouse_button", settings["shoot_key"]["mouse_button"])
	
	var err = config.save(config_path)
	if err == OK:
		#print("Settings saved")
		return
	else:
		print("Error saving settings: ", err)

func load_settings():
	var config = ConfigFile.new()
	var err = config.load(config_path)
	
	if err == OK:
		# Load audio settings
		settings["master_volume"] = config.get_value("audio", "master_volume", DEFAULT_SETTINGS["master_volume"])
		settings["music_volume"] = config.get_value("audio", "music_volume", DEFAULT_SETTINGS["music_volume"])
		settings["sfx_volume"] = config.get_value("audio", "sfx_volume", DEFAULT_SETTINGS["sfx_volume"])
		
		# Load shoot_key settings
		settings["shoot_key"]["type"] = config.get_value("shoot_key", "type", DEFAULT_SETTINGS["shoot_key"]["type"])
		settings["shoot_key"]["keycode"] = config.get_value("shoot_key", "keycode", DEFAULT_SETTINGS["shoot_key"]["keycode"])
		settings["shoot_key"]["mouse_button"] = config.get_value("shoot_key", "mouse_button", DEFAULT_SETTINGS["shoot_key"]["mouse_button"])
		
		print("Settings loaded")
	else:
		print("No settings file found, using defaults")
		settings = DEFAULT_SETTINGS.duplicate(true)  # Deep copy for nested dict

func reset_settings():
	settings = DEFAULT_SETTINGS.duplicate(true)
	save_settings()
	apply_audio_settings()
	#print("Settings reset to defaults")

# ========================================
# AUDIO APPLICATION
# ========================================

func apply_audio_settings():
	# Apply Master Volume
	var master_bus = AudioServer.get_bus_index("Master")
	if settings["master_volume"] == 0.0:
		AudioServer.set_bus_mute(master_bus, true)
	else:
		AudioServer.set_bus_mute(master_bus, false)
		AudioServer.set_bus_volume_db(master_bus, linear_to_db(settings["master_volume"]))
	
	# Apply Music Volume
	var music_bus = AudioServer.get_bus_index("Music")
	if music_bus != -1:
		if settings["music_volume"] == 0.0:
			AudioServer.set_bus_mute(music_bus, true)
		else:
			AudioServer.set_bus_mute(music_bus, false)
			AudioServer.set_bus_volume_db(music_bus, linear_to_db(settings["music_volume"]))
	
	# Apply SFX Volume
	var sfx_bus = AudioServer.get_bus_index("SFX")
	if sfx_bus != -1:
		if settings["sfx_volume"] == 0.0:
			AudioServer.set_bus_mute(sfx_bus, true)
		else:
			AudioServer.set_bus_mute(sfx_bus, false)
			AudioServer.set_bus_volume_db(sfx_bus, linear_to_db(settings["sfx_volume"]))

# ========================================
# AUDIO GETTERS/SETTERS
# ========================================

func set_master_volume(value: float):
	settings["master_volume"] = clamp(value, 0.0, 1.0)
	apply_audio_settings()

func set_music_volume(value: float):
	settings["music_volume"] = clamp(value, 0.0, 1.0)
	apply_audio_settings()

func set_sfx_volume(value: float):
	settings["sfx_volume"] = clamp(value, 0.0, 1.0)
	apply_audio_settings()

func get_master_volume() -> float:
	return settings["master_volume"]

func get_music_volume() -> float:
	return settings["music_volume"]

func get_sfx_volume() -> float:
	return settings["sfx_volume"]

# ========================================
# SHOOT KEY CONTROL
# ========================================

func set_shoot_keyboard(keycode: int):
	settings["shoot_key"]["type"] = "keyboard"
	settings["shoot_key"]["keycode"] = keycode
	print("🎮 Shoot key set to: ", OS.get_keycode_string(keycode))

func set_shoot_mouse(button: int):
	# Prevent LEFT CLICK (reserved for aiming/UI)
	if button == MOUSE_BUTTON_LEFT:
		print("⚠️ Left Click is reserved and cannot be used for shooting")
		return
	
	settings["shoot_key"]["type"] = "mouse"
	settings["shoot_key"]["mouse_button"] = button
	print("🎮 Shoot button set to: ", _get_mouse_button_name(button))

func get_shoot_key() -> Dictionary:
	return settings["shoot_key"]

func get_shoot_key_display_name() -> String:
	if settings["shoot_key"]["type"] == "keyboard":
		return OS.get_keycode_string(settings["shoot_key"]["keycode"])
	else:
		return _get_mouse_button_name(settings["shoot_key"]["mouse_button"])

func _get_mouse_button_name(button: int) -> String:
	match button:
		MOUSE_BUTTON_LEFT: return "Left Click"
		MOUSE_BUTTON_RIGHT: return "Right Click"
		MOUSE_BUTTON_MIDDLE: return "Middle Click"
		MOUSE_BUTTON_WHEEL_UP: return "Wheel Up"
		MOUSE_BUTTON_WHEEL_DOWN: return "Wheel Down"
		_: return "Mouse Button " + str(button)
