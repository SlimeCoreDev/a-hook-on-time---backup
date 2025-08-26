extends CanvasLayer
var time_value = 0.0
var music_volume = 0.0
@onready var time_label = $"MarginContainer/VBoxContainer/Time Label"
@onready var health_bar = $"MarginContainer2/Health Bar"
@onready var hurt_screen = $"Hurt Screen"
@onready var heal_screen = $"Heal Screen"
@onready var grappling_hook_cooldown = $"Grappling Hook Cooldown"

func _process(delta: float) -> void:
	time_value += delta
	var sec_value = fmod(time_value, 60)
	time_label.set_text("Time: " + str(snapped(sec_value,0.01)))
	

func set_up_health_bar(max_health, current_health):
	health_bar.set_max(max_health)
	health_bar.set_value(current_health)

func update_health_bar(current_health):
	health_bar.set_value(current_health)

func flash_hurt_screen():
	hurt_screen.set_visible(true)
	await get_tree().create_timer(0.25).timeout
	hurt_screen.set_visible(false)

func flash_heal_screen():
	heal_screen.set_visible(true)
	await get_tree().create_timer(0.25).timeout
	heal_screen.set_visible(false)
	
func update_grappling_hook_cooldown(value):
	if value <= 2:
		grappling_hook_cooldown.set_visible(true)
	elif value >= 98:
		grappling_hook_cooldown.set_visible(false)
	grappling_hook_cooldown.set_value(value)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().paused = true
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		$"Pause Menu".set_visible(true)

func _on_h_slider_value_changed(value: float) -> void:
	music_volume = value
	get_parent().get_world_node().change_music_volume(value)


func _on_resume_button_pressed() -> void:
	get_tree().paused = false
	$"Pause Menu".set_visible(false)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _on_quit_button_pressed() -> void:
	get_tree().quit()
