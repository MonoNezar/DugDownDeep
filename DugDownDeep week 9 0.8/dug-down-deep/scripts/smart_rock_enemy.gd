extends Area2D
const	SPEED = 100.0
var direction = -1
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var ray_cast_right: RayCast2D = $RayCastRight
@onready var ray_cast_left: RayCast2D = $RayCastLeft
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@export var enemy_id: String = ""
@onready var hit_sound: AudioStreamPlayer2D = $"Hit  sound"


var alive: bool = true
signal player_died

# Called when the node enters the scene tree for the first time.
func _get_unique_id()-> String:
	if not enemy_id.is_empty():
		return enemy_id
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
	print("Checking enemy ID: ", id, "defeated=", GameState.is_enemy_defeated(id))
	if GameState.is_enemy_defeated(id):
		queue_free()
		return

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float):
	if !alive:
		return
	
	if ray_cast_right.is_colliding():
		direction = -1
		animated_sprite_2d.flip_h = false
	if ray_cast_left.is_colliding():
		direction = 1
		animated_sprite_2d.flip_h = true
	position.x += direction * SPEED * delta
	
	

func _on_body_entered(body: Node2D) -> void:
	var source_pos: Vector2 = global_position
	if body.name == "Player" and body.alive :
		emit_signal("player_died", body, source_pos)
		
func die() -> void:
	hit_sound.play()
	GameState.mark_enemy_defeated(_get_unique_id())
	print("rock died")
	collision_shape_2d.disabled = true
	animated_sprite_2d.animation = "Hit"
	alive = false



func _on_animated_sprite_2d_animation_looped() -> void:
	if animated_sprite_2d.animation == "Hit":
		queue_free()
