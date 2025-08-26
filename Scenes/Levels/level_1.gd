extends Node3D

@onready var enemies_container = $Enemies
@onready var audio_player = $AudioStreamPlayer
var enemy_nodes_dict : Dictionary

func _ready() -> void:
	#print(enemies_container.get_children())
	for i in enemies_container.get_children():
		#print(i.get_children())
		for j in i.get_children():
			#print(j)
			#print(i)
			if j.is_in_group("enemy") and j.has_signal("killed"):
				#print(j)
				j.killed.connect(enemy_died)
				#print(enemy_nodes_dict.get(i))
				if not enemy_nodes_dict.get(i):
					#print("Added new key")
					enemy_nodes_dict[i] = 0
				enemy_nodes_dict[i] = enemy_nodes_dict[i] + 1
				#print(enemy_nodes_dict)
				#print(enemy_nodes_dict[i])

func enemy_died(parent_node):
	if not enemy_nodes_dict.get(parent_node):
		return
	enemy_nodes_dict[parent_node] -= 1
	if enemy_nodes_dict[parent_node] <= 0:
		parent_node.call_deferred("queue_free")

func change_music_volume(value):
	$AudioStreamPlayer.set_volume_db(value)

func _on_audio_stream_player_finished() -> void:
	audio_player.play()
