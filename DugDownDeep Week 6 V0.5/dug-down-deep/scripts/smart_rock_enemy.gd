extends Area2D
const	SPEED = 100.0
var direction = -1
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var ray_cast_right: RayCast2D = $RayCastRight
@onready var ray_cast_left: RayCast2D = $RayCastLeft


var alive: bool = true
signal player_died

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float):
	if ray_cast_right.is_colliding():
		direction = -1
		animated_sprite_2d.flip_h = false
	if ray_cast_left.is_colliding():
		direction = 1
		animated_sprite_2d.flip_h = true
	position.x += direction * SPEED * delta
	




func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player"  :
		emit_signal("player_died", body)



func die() -> void:
	animated_sprite_2d.animation = "Hit"
	alive = false
	print("You hit him finally")
	queue_free()
