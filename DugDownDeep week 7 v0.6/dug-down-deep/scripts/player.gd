extends CharacterBody2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var pickaxe_sprite: AnimatedSprite2D = $Pickaxe/PickaxeSprite
@export var attacking = false
@onready var attack_timer: Timer = $Pickaxe/AttackTimer
@onready var enemies: Node2D = $"../Enemies"
@onready var ladders: Node2D = $"../Ladders"

var CLIMB_SPEED := 150.0
var SPEED = 300.0
const JUMP_VELOCITY = -900.0
const LADDER_JUMP_COOLDOWN := 0.15
var alive = true
var can_move = true
var climbing = false
var ladder_jump_timer := 0.0


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("Attack"):
		attack()

func _physics_process(delta: float) -> void:

	if !alive:
		return
	if attacking:
		return
	if ladder_jump_timer > 0.0:
		ladder_jump_timer -= delta
		climbing = false
	else: 
		climb()
		
	if climbing:
			if can_move:
				
				if Input.is_action_just_pressed("Jump off"):
					climbing = false
					ladder_jump_timer = LADDER_JUMP_COOLDOWN
					velocity.y = JUMP_VELOCITY
					animated_sprite_2d.play("Jump")
					move_and_slide()
					return
				
				var v_dir := Input.get_axis("Move up", "Move down")
				var h_dir := Input.get_axis("Backward", "Forward")
				velocity.y = v_dir * CLIMB_SPEED
				velocity.x = h_dir * (SPEED * 0.5)
				if abs(velocity.y) > 1.0 or abs(velocity.x) > 1.0:
					animated_sprite_2d.animation = "Climb"
				else:
					animated_sprite_2d.animation = "Climb"
					animated_sprite_2d.pause()
				if abs(velocity.y) > 1.0 or abs(velocity.x) > 1.0:
					animated_sprite_2d.play("Climb")
				if h_dir > 0.0:
					animated_sprite_2d.flip_h = false
					pickaxe_sprite.flip_h = false
				elif h_dir < 0.0:
					animated_sprite_2d.flip_h = true
					pickaxe_sprite.flip_h = true
			
				move_and_slide()
			return
		
	
	
	if not is_on_floor():
		velocity += get_gravity() * delta
		animated_sprite_2d.animation ="Jump"
		

	if velocity.x > 1 or velocity.x < -1 :
		animated_sprite_2d.animation ="Run"
	else :
		animated_sprite_2d.animation ="Idle"
	
	# Add the gravity.


	if can_move:
		# Handle jump.

			if Input.is_action_pressed("Run"):
				SPEED = 500
				CLIMB_SPEED = 250
			elif Input.is_action_just_released("Run"):
				SPEED = 300
				CLIMB_SPEED = 150
			if Input.is_action_just_pressed("Jump") and is_on_floor():
				velocity.y = JUMP_VELOCITY

			# Get the input direction and handle the movement/deceleration.
			# As good practice, you should replace UI actions with custom gameplay actions.
			var direction := Input.get_axis("Backward", "Forward")
			if direction:
				velocity.x = direction * SPEED
			else:
				velocity.x = move_toward(velocity.x, 0, SPEED)
			move_and_slide()
			
			if direction == 1.0:
				animated_sprite_2d.flip_h = false
				pickaxe_sprite.flip_h = false
			elif direction == -1.0:
					animated_sprite_2d.flip_h = true
					pickaxe_sprite.flip_h = true
					
func die() -> void:
	animated_sprite_2d.animation = "Hit"
	alive = false
	
func climb() ->void:
	var overlapping_objects =$Player.get_overlapping_areas()
	var touching_ladder := false
	for area in overlapping_objects:
		if area.get_parent() == ladders:
			touching_ladder = true
			break
	if touching_ladder != climbing:
		climbing = touching_ladder
		if climbing:
			print("climbing")
		else:
			print("not climbing")

func attack():
	if !alive or !Variables.unlock_pickaxe:
		return
	var overlapping_objects = $Pickaxe.get_overlapping_areas()
	for area in overlapping_objects:
		print(overlapping_objects)
		if area.get_parent() == enemies:
			area.die()
			Variables.Rocks_killed += 1
			Variables.Rocks_killed_in_level += 1
			print (Variables.Rocks_killed)
	
	attacking = true
	animated_sprite_2d.animation = "Attack"
	pickaxe_sprite.animation = "Attacking"
	attack_timer.start()
	


func _on_attack_timer_timeout() -> void:
	attacking = false
	pickaxe_sprite.animation = "Idle"
