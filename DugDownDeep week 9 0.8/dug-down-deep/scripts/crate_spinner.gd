extends Control

@export var card_width: float = 140
@export var card_spacing: float = 8.0
@export var total_card: int = 8
@export var winner_index: int = 40
@export var spin_duration: float = 4.8

@onready var mask: Control = $ViewportMask
@onready var strip: HBoxContainer = $ViewportMask/Strip

var loot_pool: Array[Dictionary] = [
	{"name": "Speed", "rarity": Color("#4b69ff"), "weight": 65 },
	{"name": "Jump", "rarity": Color("#8827ff"), "weight": 25 },
	{"name": "Health", "rarity": Color("#eb4b4b"), "weight": 10 }
]

var _last_tick_slot : int = -1 
var _spinning: bool = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	mask.clip_contents = true
	strip.add_theme_color_override("seperation", int(card_spacing))

func start_spin() -> void:
	if _spinning:
		return
	_spinning = true
	_last_tick_slot = -1
	var winner := _pick_weighted_item()
	_populate_strip(winner)

	await get_tree().process_frame
	
	var slot_pitch := card_width + card_spacing
	var mask_center := mask.size.x * 0.5
	var winner_center:= winner_index * slot_pitch + (card_width *0.5)
	var jitter := randf_range(-card_width * 0.22, card_width *0.22)
	var target_x := mask_center - winner_center + jitter
	
	strip.position.x = mask_center - (card_width * 0.5)
	var tween := create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_QUINT)
	tween.tween_property(strip, "position.x", target_x, spin_duration)
	tween.finished.connect(_on_spin_finished.bind(winner))
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if not _spinning:
		return
	var slot_pitch := card_width + card_spacing
	var center_offset := (mask.size.x * 0.5) - strip. position.x
	var current_slot := int(floor(center_offset / slot_pitch))
	if current_slot != _last_tick_slot and current_slot >= 0:
		_last_tick_slot = current_slot
func _on_spin_finished(winner: Dictionary)-> void:
	_spinning = false
	print("won:", winner["name"])


func _populate_strip(winner: Dictionary)-> void:
	for child in strip.get_children():
		child.queue_free()
	
	for i in range(total_card):
		var item := winner if i == winner_index else _pick_weighted_item()
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(card_width, mask.size.y - 16.0)
		
		var rarity_bar := ColorRect.new()
		rarity_bar.color = item["rarity"]
		rarity_bar.custom_maximum_size = Vector2(0, 8)
		
		var label := Label.new()
		label.text = item["name"]
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		
		var vbox := VBoxContainer.new()
		vbox.add_child(rarity_bar)
		vbox.add_child(label)
		card.add_child(vbox)
		strip.add_child(card)
		




func _pick_weighted_item() -> Dictionary:
	var total_weight := 0
	for entry in loot_pool:
		total_weight += int(entry["weight"])
	var roll :int= randi() % max(total_weight, 1)
	var running := 0
	for entry in loot_pool:
		running += int(entry["weight"])
		if roll < running:
			return entry
	return loot_pool[0]
