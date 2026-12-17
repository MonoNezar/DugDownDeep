extends Area2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@export var gold_id: String = ""
signal collected

func _get_unique_id()-> String:
	if not gold_id.is_empty():
		return gold_id
	var level_root: Node = self
	var current: Node = get_parent()
	while current != null:
		if not current.scene_file_path.is_empty():
			level_root = current
			break
		current = current.get_parent()
	var rel_path := str(level_root.get_path_to(self))
	return "%s::%s" % [level_root.scene_file_path, rel_path]

func _ready() -> void:
	var id:= _get_unique_id()
	print("Checking Gold ID: ", id, " collected=", GameState.is_gold_collected(id))
	if GameState.is_gold_collected(id):
		queue_free()
		return


func _on_body_entered(_body: Node2D) -> void:
	animated_sprite_2d.animation = "collected"
	collected.emit()
	call_deferred("_disable_collision")
	GameState.mark_gold_collected(_get_unique_id())

func _disable_collision() -> void:
	
	collision_shape_2d.disabled = true
	


func _on_animated_sprite_2d_animation_looped() -> void:
	if animated_sprite_2d.animation == "collected":
		queue_free()
		
