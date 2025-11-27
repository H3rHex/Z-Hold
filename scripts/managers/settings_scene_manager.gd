extends Node2D

# Node references
@onready var animation_player := $AnimationPlayer

# State variables for the Rebinding System
var is_listening := false
var listening_action := ""
var listening_button : Button = null

func _ready() -> void:
	animation_player.play("dead_scene")
	
	# --- 1. Audio Sliders Initialization ---
	for slider in get_tree().get_nodes_in_group("settings_slider"):
		# Connect 'value_changed' signal passing the slider itself as an argument (bind)
		var cb_slider = Callable(self, "_on_volume_slider_changed").bind(slider)
		if not slider.is_connected("value_changed", cb_slider):
			slider.value_changed.connect(cb_slider)
		
		# Load initial value from SettingsManager
		if slider.has_meta("bus_name"):
			var bus = slider.get_meta("bus_name")
			var current_vol = 0.0
			
			# Get volume based on the bus
			match bus:
				"Master": current_vol = SettingsManager.get_master_volume()
				"Music": current_vol = SettingsManager.get_music_volume()
				"SFX":    current_vol = SettingsManager.get_sfx_volume()
			
			# Adjust slider (0-100) and update label
			slider.value = current_vol * 100
			update_volume_label(slider, slider.value)
	
	# --- 2. Input Buttons Initialization ---
	for btn in get_tree().get_nodes_in_group("settings_input_button"):
		# Connect 'pressed' signal passing the button itself as an argument
		var cb = Callable(self, "_on_settings_input_button_pressed").bind(btn)
		if not btn.is_connected("pressed", cb):
			btn.connect("pressed", cb)
		
		# Display current binding text
		if btn.has_meta("action"):
			update_button_text(btn, btn.get_meta("action"))

# --- INPUT CONTROL (Rebinding System) ---

func _input(event: InputEvent) -> void:
	if not is_listening:
		return
	
	# 1. Cancel rebind with ESCAPE
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			stop_listening()
			get_viewport().set_input_as_handled()
			return
	
	# 2. Capture Keyboard
	if event is InputEventKey and event.pressed and not event.echo:
		var new_binding = {
			"type": "keyboard",
			"keycode": event.keycode,
			"mouse_button": 0
		}
		apply_binding(new_binding)
		get_viewport().set_input_as_handled()
		
	# 3. Capture Mouse
	elif event is InputEventMouseButton and event.pressed:
		# Block Left Click to avoid breaking UI interactions
		if event.button_index == MOUSE_BUTTON_LEFT:
			var label = listening_button.get_node_or_null("insert_label")
			if label: label.text = "Left Click Reserved!"
			return
			
		var new_binding = {
			"type": "mouse",
			"keycode": 0,
			"mouse_button": event.button_index
		}
		apply_binding(new_binding)
		get_viewport().set_input_as_handled()

func _on_settings_input_button_pressed(caller_button: Button) -> void:
	# Identify which action we are reconfiguring
	var action = ""
	if caller_button.has_meta("action"):
		action = str(caller_button.get_meta("action"))
	else:
		return

	# Activate listening mode
	is_listening = true
	listening_action = action
	listening_button = caller_button
	
	# Visual feedback: Change button text
	listening_button.text = "Listening..."
	
	# Visual feedback: Show helper label
	var label = caller_button.get_node_or_null("insert_label")
	if label:
		label.visible = true
		label.text = "Press any key..."
	else:
		# Fallback: find first Label child
		for child in caller_button.get_children():
			if child is Label:
				child.visible = true
				child.text = "Press any key..."
				break

	# Consume event to avoid phantom input
	get_viewport().set_input_as_handled()

func stop_listening():
	is_listening = false
	
	if listening_button:
		# Hide helper label
		var label = listening_button.get_node_or_null("insert_label")
		if label:
			label.visible = false
		
		# Restore readable text (e.g., "Shoot: Z")
		update_button_text(listening_button, listening_action)
	
	listening_button = null
	listening_action = ""

func apply_binding(new_binding: Dictionary) -> void:
	# Save to Autoload (in memory)
	if SettingsManager.settings.has(listening_action):
		SettingsManager.settings[listening_action] = new_binding
		print("[Settings] Binding updated for: ", listening_action, " -> ", new_binding)
	else:
		print("[Error] Action not found in SettingsManager: ", listening_action)

	stop_listening()

# --- AUDIO CONTROL ---

func _on_volume_slider_changed(value: float, slider: Slider) -> void:
	if not slider.has_meta("bus_name"): return
	
	var bus = slider.get_meta("bus_name")
	var vol_db = value / 100.0 # Convert 0-100 to 0.0-1.0 for the AudioServer
	
	# Update backend
	match bus:
		"Master": SettingsManager.set_master_volume(vol_db)
		"Music": SettingsManager.set_music_volume(vol_db)
		"SFX":    SettingsManager.set_sfx_volume(vol_db)
	
	# Update UI
	update_volume_label(slider, value)

func update_volume_label(slider: Slider, value: float) -> void:
	# --- FIX: SIBLING LOOKUP ---
	# Based on your image: Tittle (Parent) -> [Slider, Percentage] (Children/Siblings)
	# So we must go up to the parent first to find the "Percentage" sibling.
	var parent = slider.get_parent()
	
	if parent:
		var percentage_label = parent.get_node_or_null("Percentage")
		if percentage_label and percentage_label is Label:
			percentage_label.text = str(int(value)) + "%"
		else:
			# Debug info if hierarchy is still different
			print("[UI Error] 'Percentage' label not found as sibling of: ", slider.name)

# --- HELPERS & BUTTONS ---

func update_button_text(btn: Button, action: String):
	if not SettingsManager.settings.has(action): 
		return
	
	var bind = SettingsManager.settings[action]
	var key_string = ""
	
	# Translate internal code to readable text
	if bind.type == "keyboard":
		key_string = OS.get_keycode_string(bind.keycode)
	elif bind.type == "mouse":
		match bind.mouse_button:
			MOUSE_BUTTON_RIGHT: key_string = "Right Click"
			MOUSE_BUTTON_MIDDLE: key_string = "Middle Click"
			_: key_string = "Mouse Btn " + str(bind.mouse_button)
			
	var readable_action = action.replace("_key", "").capitalize()
	btn.text = readable_action + ": " + key_string

func _on_save_button_pressed() -> void:
	SettingsManager.save_settings()

func _on_reset_button_pressed() -> void:
	SettingsManager.reset_settings()
	
	# Visually refresh input buttons
	for btn in get_tree().get_nodes_in_group("settings_input_button"):
		if btn.has_meta("action"):
			var action = btn.get_meta("action")
			update_button_text(btn, action)
	
	# Visually refresh audio sliders
	for slider in get_tree().get_nodes_in_group("settings_slider"):
		if slider.has_meta("bus_name"):
			var bus = slider.get_meta("bus_name")
			var def_vol = 0.0
			match bus:
				"Master": def_vol = SettingsManager.get_master_volume()
				"Music": def_vol = SettingsManager.get_music_volume()
				"SFX":    def_vol = SettingsManager.get_sfx_volume()
			slider.value = def_vol * 100
			update_volume_label(slider, slider.value)

func _on_exit_button_pressed() -> void:
	SettingsManager.save_settings() 
	get_tree().change_scene_to_file("res://scene/main_menu_scene.tscn")
