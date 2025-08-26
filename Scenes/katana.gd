extends Node3D

@onready var animation_player = $AnimationPlayer
@onready var hitbox = $"Pivot/Katana model/Hitbox"
var knockback = 20.0

func play_animation(animation_category):
	if animation_category == "Attack":
		animation_player.play("Attack_1")
		if hitbox:
			hitbox.set_monitoring(true)


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "Attack_1":
		animation_player.play("Idle")
		hitbox.set_monitoring(false)


func _on_hitbox_body_entered(body: Node3D) -> void:
	if body.is_in_group("enemy"):
		#print("Hit enemy")
		var dir = get_parent().global_position.direction_to(body.global_position)
		dir.y += 0.3
		var stagger = dir * knockback
		#print(stagger)
		body.get_hit(stagger)
		#print(lerp(4,3,0.1))
