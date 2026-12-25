extends Area2D
var opened:bool = false
signal OpenLootscreen
@export var chest_id: String = ""

func _ready() -> void:
	var id:= _get_unique_id()
	print("Checking Chest ID: ", id, " opened=", GameState.is_chest_opened(id))
	if GameState.is_chest_opened(id):
		opened = true
		return

func _get_unique_id()-> String:
	if not chest_id.is_empty():
		return chest_id
	var level_root: Node = self
	var current: Node = get_parent()
	while current != null:
		if not current.scene_file_path.is_empty():
			level_root = current
			break
		current = current.get_parent()
	var rel_path := str(level_root.get_path_to(self))
	return "%s::%s" % [level_root.scene_file_path, rel_path]

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" and not opened:
		emit_signal("OpenLootscreen", body)
		print("You opened chest")
		opened = true
		GameState.mark_chest_opened(_get_unique_id())
