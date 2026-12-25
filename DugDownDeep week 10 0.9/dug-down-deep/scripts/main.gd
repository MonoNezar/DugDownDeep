extends Node2D
var level: int = Variables.level
@onready var score_label: Label = $HUD/ScorePanel/ScoreLabel
@onready var fade: ColorRect = $HUD/Fade
@onready var death_count_label: Label = $"HUD/Death Counter/DeathCountLabel"
@onready var timer_label: Label = $HUD/Timer/TimerLabel
@onready var control_node: CanvasLayer = $"Control/Touch Controls"
@onready var Player: CharacterBody2D = $Level/Player
@onready var EXIT: Area2D = $Level/Exit
@onready var loot_ui: CanvasLayer = $LootUI

@export var level_numbers: Array[int] = [ 2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20]
var Levels_with_lootchest: Array[int] = []
@onready var crate_spinner: Control = $LootUI/Control
var _active_player: CharacterBody2D = null
var score: int = 0
var current_level: Node = null
var death_count: int = 0
var runtime: float
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	randomize()
	var pool := level_numbers.duplicate()
	pool.shuffle()
	var count := mini(4, pool.size())
	Levels_with_lootchest = pool.slice(0, count)
	Levels_with_lootchest.append(1)
	print(Levels_with_lootchest)
	for child in get_children():
		if _looks_like_level(child):
			apply_level_rules(child, Variables.level)
	
	
	var is_mobile: bool = DisplayServer.is_touchscreen_available()
	if is_mobile:
		control_node.show()
		print("YOU ARE IN MOBILE")
	else:
		control_node.hide()
		print("You are not in mobile")

	fade.modulate.a =1.0
	current_level = get_node("Level")
	await _load_level(Variables.level, true, false, false)
	if crate_spinner and crate_spinner.has_signal("LootChest_finished"):
		if not crate_spinner.LootChest_finished.is_connected(_on_loot_chest_finished):
			crate_spinner.LootChest_finished.connect(_on_loot_chest_finished)




func _load_level(level_number: int, first_load: bool, reset_score: bool, re_entering: bool) -> void:
	if not first_load and Variables.Speedrun_mode:
		await _fade(0.0)
	if not first_load and not Variables.Speedrun_mode:
		await _fade(1.0)
	if reset_score:
		score = 0
		score_label.text = "SCORE: 0"
	if re_entering:
		Variables.player_re_entered = true
	if current_level != null and is_instance_valid(current_level):
		current_level.queue_free()
		current_level = null

	var level_path = "res://Scenes/level%s.tscn" %level_number
	var packed := load(level_path) as PackedScene
	if packed == null:
		push_error("Failed to load level"+ level_path)
		return
	var level_instance := packed.instantiate()
	level_instance.name = "LevelRoot"
	add_child(level_instance)
	current_level = level_instance
	
	apply_level_rules(current_level, level_number)
	
	_setup_level(current_level)
	await _fade(0.0)


func _setup_level(level_root: Node) -> void:
	var exit =level_root.get_node_or_null("Exit")
	if exit:
		exit.body_entered.connect(_on_exit_body_entered)

	var enterance = level_root.get_node_or_null("Enterance")
	if enterance:
		enterance.body_entered.connect(_on_enterance_body_entered)
	var golds = level_root.get_node_or_null("Golds")
	if golds:
		for gold in golds.get_children():
			gold.collected.connect(increase_score)

	var enemies = level_root.get_node_or_null("Enemies")
	if enemies:
		for enemy in enemies.get_children():
			enemy.player_died.connect(_on_player_died)
	var kill_blocks = level_root.get_node_or_null("Kill Blocks")
	if kill_blocks:
		for kill_block in kill_blocks.get_children():
			kill_block.player_died.connect(_on_player_died)
	var loot_chest = level_root.get_node_or_null("LootChest")
	if loot_chest and loot_chest.has_signal("OpenLootscreen"):
		if not loot_chest.OpenLootscreen.is_connected(open_loot_chest):
			loot_chest.OpenLootscreen.connect(open_loot_chest)
func apply_level_rules(level_node: Node, level_number: int)-> void:
	var target :=  level_node.find_child("LootChest", true, false)
	if target == null:
		return
	if level_number in Levels_with_lootchest:
		if target is Area2D:
			target.show()
	else:
			target.queue_free()

func _looks_like_level(node:Node)-> bool:
	return node.is_in_group("level") or node.name.begins_with("Level")

func _on_exit_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		print("level",level)
		level += 1
		Variables.player_re_entered = false
		body.can_move = false
		await _load_level(level, false, true, false)

func _on_enterance_body_entered(body: Node2D)-> void:
	if body.name == "Player":
		print("level",level)
		level -=1
		body.can_move = false
		await _load_level(level, false, false, true)

func _on_player_died(body, source_pos):
	body.die(source_pos)
	death_count += 1
	score_label.text = "Gold: %s" % score
	death_count_label.text = "Death-Counter: %s" % death_count
	if Variables.Hardmode:
		await _load_level(level, false, false, false)
	if Variables.Player_Health <= 0:
		await _load_level(level, false, false, false)
		Variables.Player_Health = 100

func open_loot_chest(player: CharacterBody2D)-> void:
	if loot_ui == null or crate_spinner == null:
		return
	_active_player = player
	_active_player.can_move = false
	loot_ui.show()
	crate_spinner.show()
	crate_spinner.start_spin()
	if crate_spinner.has_method("start_spin"):
		crate_spinner.start_spin()
	

func _on_loot_chest_finished(reward: Dictionary) -> void:
	var reward_name = str(reward.get("name", ""))
	match  reward_name:
		"Speed": Variables.Rocks_killed_in_level += 5
		"Jump": Variables.Rocks_killed += 5
		"Health": Variables.Player_Health += 100
		_:
				if reward_name.is_valid_int():
					score += int(reward_name)
					score_label.text = "Gold: %s" % score
	if _active_player != null and is_instance_valid(_active_player):
		_active_player.can_move = true
		_active_player = null
		await get_tree().create_timer(0.8).timeout
		if loot_ui != null:
			loot_ui.hide()
func increase_score() -> void:
	score += 1
	print(score)
	score_label.text = "Gold: %s" % score


func _fade(to_alpha: float) -> void:
	var tween := create_tween()
	if Variables.Speedrun_mode:
		tween.tween_property(fade,"modulate:a", to_alpha, 0.0)
	if not Variables.Speedrun_mode:
		tween.tween_property(fade,"modulate:a", to_alpha, 1.0)

	await tween.finished


func _on_timer_timeout() -> void:

	runtime += 0.1
	timer_label.text = "RunTime:
%s Seconds" %snapped(runtime,0.1)

func _mobile_controls()-> void:
	var mobilecontrol = get_node("Control")
	mobilecontrol.mobilecontrols.connect(increase_score)
