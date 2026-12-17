extends Node2D


signal player_died

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Player" and body.alive :
		emit_signal("player_died", body)
