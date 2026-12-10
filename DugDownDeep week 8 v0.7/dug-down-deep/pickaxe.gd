extends Node2D
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass 

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func _on_pickaxe_entered(body: Node2D) -> void:
	if body.name == "Player" and body.alive :
		Variables.unlock_pickaxe = true
		print("Player got the pick fr")
