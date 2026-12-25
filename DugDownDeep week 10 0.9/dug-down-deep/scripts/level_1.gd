extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var camera_2d: Camera2D = $Camera2D
var player_inbounds: bool = true
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.





func _on_level_bounds_body_entered(body: Node2D) -> void:
	if body == player and player_inbounds:
		player_inbounds = false
		_camera_movement(Vector2(793.0,360.0))


func _camera_movement(Camera_position: Vector2):
	var tween = create_tween()
	tween.tween_property(camera_2d,"global_position", Camera_position, 0.5)


func _on_level_bounds_body_exited(body: Node2D) -> void:
	if body == player and not player_inbounds:
			_camera_movement(Vector2(641.0,360.0))
			player_inbounds = true
