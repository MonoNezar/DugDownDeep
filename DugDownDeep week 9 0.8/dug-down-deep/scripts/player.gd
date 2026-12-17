extends CharacterBody2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var pickaxe_sprite: AnimatedSprite2D = $Pickaxe/PickaxeSprite
var attacking = false
@onready var attack_timer: Timer = $Pickaxe/AttackTimer
@onready var right_hit_box: CollisionShape2D = $"Pickaxe/Right Hit box"
@onready var left_hit_box: CollisionShape2D = $"Pickaxe/Left Hit box"
@onready var up_hit_box: CollisionShape2D = $"Pickaxe/Up hit box"
@onready var exit: Area2D = $"../Exit"
@onready var spawn_point_indicator: Area2D = $"../Spawn point indicator"
@onready var jump_sound: AudioStreamPlayer2D = $"Jump sound"
@onready var attack_sound: AudioStreamPlayer2D = $"Attack sound"
@onready var walking_sound: AudioStreamPlayer2D = $"Walking sound"





var CLIMB_SPEED := 150.0
var SPEED = 300.0
const JUMP_VELOCITY = -900.0
const LADDER_JUMP_COOLDOWN := 0.15
var alive = true
var can_move = true
var climbing = false
var ladder_jump_timer := 0.0

func _get_ladders_container()-> Node2D:
	var root := get_tree().current_scene
	if root == null:
		return null
	var found := root.find_child("Ladders",true, false)
	return found as Node2D

func _get_enemies_container()-> Node2D:
	var root := get_tree().current_scene
	if root == null:
		return null
		
	var found := root.find_child("Enemies", true, false)
	return found as Node2D



func _ready() -> void:
	if Variables.player_re_entered:
		position.x = spawn_point_indicator.position.x - 100
		position.y = spawn_point_indicator.position.y
		print("Level Re entered")

		
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("Attack"):
		attack()
		attacking = true

func _physics_process(delta: float) -> void:

	if !alive:
		_update_walking_sound()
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
				walking_sound.pitch_scale = 1.5
				SPEED = 500
				CLIMB_SPEED = 250
			elif Input.is_action_just_released("Run"):
				walking_sound.pitch_scale = 1
				SPEED = 300
				CLIMB_SPEED = 150
			if Input.is_action_just_pressed("Jump") and is_on_floor():
				velocity.y = JUMP_VELOCITY
				jump_sound.play()
				right_hit_box.disabled = false
				left_hit_box.disabled = false
				up_hit_box.disabled = false
				

			# Get the input direction and handle the movement/deceleration.
			# As good practice, you should replace UI actions with custom gameplay actions.
			var direction := Input.get_axis("Backward", "Forward")
			if direction:
				velocity.x = direction * SPEED
			
			else:
				velocity.x = move_toward(velocity.x, 0, SPEED)
				walking_sound.stop()
			move_and_slide()
			_update_walking_sound()
			if direction == 1.0:
				animated_sprite_2d.flip_h = false
				pickaxe_sprite.flip_h = false
				right_hit_box.disabled = false
				left_hit_box.disabled = true
				up_hit_box.disabled = true
			elif direction == -1.0:
					animated_sprite_2d.flip_h = true
					pickaxe_sprite.flip_h = true
					right_hit_box.disabled = true
					left_hit_box.disabled = false
					up_hit_box.disabled = true
func die() -> void:
	animated_sprite_2d.animation = "Hit"
	alive = false
	walking_sound.stop()

func _update_walking_sound()-> void:
	if walking_sound == null:
		return
	var should_walking_sound :bool = (
	alive
	and can_move
	and not attacking
	and not climbing
	and is_on_floor()
	and abs(velocity.x) > 1.0
	)
	if should_walking_sound:
		if not walking_sound.playing:
			walking_sound.play()
	else:
		if walking_sound.playing:
			walking_sound.stop()

func climb() ->void:
	var current_ladder := _get_ladders_container()
	if current_ladder == null:
		climbing = false
		return
	var overlapping_objects =$Player.get_overlapping_areas()
	var touching_ladder := false
	for area in overlapping_objects:
		if area.get_parent() == current_ladder:
			touching_ladder = true
			break
	if touching_ladder != climbing:
		climbing = touching_ladder
		if climbing:
			print("climbing")
		else:
			print("not climbing")

func attack()-> void:
	if !alive or !Variables.unlock_pickaxe and Variables.level < 10:
		return
	attacking = true
	if not attack_sound.playing:
		attack_sound.play()
	var enemies_container := _get_enemies_container()
	if enemies_container == null:
		print("Enemies not found in current scene")
		return
	var overlapping_objects = $Pickaxe.get_overlapping_areas()
	for area in overlapping_objects:
		print(overlapping_objects)
		print(enemies_container)
		if area.get_parent() == enemies_container and area.has_method("die"):
			area.die()
			Variables.Rocks_killed += 1
			Variables.Rocks_killed_in_level += 1
			print (Variables.Rocks_killed)
	
	attacking = true
	animated_sprite_2d.animation = "Attack"
	pickaxe_sprite.animation = "Attacking"
	attack_timer.start()
	attack_sound.play()
	


func _on_attack_timer_timeout() -> void:
	attacking = false
	pickaxe_sprite.animation = "Idle"
