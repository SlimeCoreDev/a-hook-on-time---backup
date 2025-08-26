extends Node3D

@onready var animation_player = $AnimationPlayer
@onready var hitbox = $"Pivot/Katana model/Hitbox"
var knockback = 25.0

signal player_hit
signal finish_attacking

func play_animation(animation_category):
	if animation_category == "Attack":
		animation_player.play("Attack_1")

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "Attack_1":
		animation_player.play("Idle")
		finish_attacking.emit()
		if hitbox:
			hitbox.set_monitoring(false)


func _on_hitbox_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_hit.emit()
		var dir = get_parent().global_position.direction_to(body.global_position)
		var stagger = dir * knockback
		body.get_hit(stagger)
		#print(stagger)
		#print("Hit player")
		#print(lerp(4,3,0.1))
		
func activate_katana_hitbox():
	if hitbox:
		hitbox.set_monitoring(true)

func deactivate_katana_hitbox():
	if hitbox:
		hitbox.set_monitoring(false)
