extends Area2D
const SPEED = 100.0
const FALL_SPEED = 350.0
var direction = 1
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var ray_cast_right: RayCast2D = $"RayCast2D Right"
@onready var ray_cast_left: RayCast2D = $"RayCast2D Left"
@onready var ray_cast_downwards: RayCast2D = $"RayCast2D Downwards"

var grounded: bool = false
var alive: bool = true
var hit_animation_done = false
signal player_died


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if !alive:
		
		if not grounded:
			if ray_cast_downwards.is_colliding():
				var hit_point: Vector2 = ray_cast_downwards.get_collision_point()
				global_position.y = hit_point.y - ray_cast_downwards.target_position.y
				grounded = true
			else:
				position.y += FALL_SPEED * delta
		if hit_animation_done and grounded:
			queue_free()
		return
		
	if ray_cast_right.is_colliding():
		direction = -1
		animated_sprite_2d.flip_h = true
	if ray_cast_left.is_colliding():
		direction = 1
		animated_sprite_2d.flip_h = false
	position.x += direction * SPEED * delta
	



func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" and body.alive :
		emit_signal("player_died", body)

func die() -> void:
	print("bat died")
	alive = false
	grounded = false
	hit_animation_done = false
	collision_shape_2d.disabled = true
	animated_sprite_2d.animation = "Hit"


func _on_animated_sprite_2d_animation_looped() -> void:
	if animated_sprite_2d.animation == "Hit":
		hit_animation_done = true
