extends Node2D
var level: int = Variables.level
@onready var score_label: Label = $HUD/ScorePanel/ScoreLabel
@onready var fade: ColorRect = $HUD/Fade
@onready var death_count_label: Label = $"HUD/Death Counter/DeathCountLabel"
@onready var timer_label: Label = $HUD/Timer/TimerLabel
@onready var control_node: CanvasLayer = $"Control/Touch Controls"
@onready var Player: CharacterBody2D = $Level/Player
@onready var EXIT: Area2D = $Level/Exit

@export var level_numbers: Array[int] = [1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,19,20]
var Levels_with_lootchest: Array[int] = []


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
	print(Levels_with_lootchest)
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
	if current_level:
		current_level.queue_free()

	var level_path = "res://Scenes/level%s.tscn" %level_number
	current_level = load(level_path).instantiate()
	add_child(current_level)
	current_level.name = "LevelRoot"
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
