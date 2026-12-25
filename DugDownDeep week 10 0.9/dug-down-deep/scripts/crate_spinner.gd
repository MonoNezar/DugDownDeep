extends Control
signal LootChest_finished(reward: Dictionary)
@export var card_width: float = 140
@export var card_spacing: float = 8.0
@export var total_card: int = 50
@export var winner_index: int = 40
@export var spin_duration: float = 4.8

@onready var mask: Control = $ViewportMask
@onready var strip: HBoxContainer = $ViewportMask/Strip
@onready var tick_sound: AudioStreamPlayer = $TickSound

@export var min_tick_pitch: float = 0.85
@export var max_tick_pitch: float = 1.15

var _prev_strip_x: float = 0.0

var loot_pool: Array[Dictionary] = [
	{"name": "Speed", "rarity": Color("#4b69ff"), "weight": 65 },
	{"name": "Jump", "rarity": Color("#8827ff"), "weight": 25 },
	{"name": "Health", "rarity": Color("#eb4b4b"), "weight": 10 },
	{"name": "1", "rarity": Color("#4b69ff"), "weight": 65 },
	{"name": "2", "rarity": Color("#8827ff"), "weight": 25 },
	{"name": "3", "rarity": Color("#eb4b4b"), "weight": 10 },
	{"name": "4", "rarity": Color("#4b69ff"), "weight": 65 },
	{"name": "5", "rarity": Color("#8827ff"), "weight": 25 },
	{"name": "6", "rarity": Color("#eb4b4b"), "weight": 10 },
	{"name": "7", "rarity": Color("#4b69ff"), "weight": 65 },
	{"name": "8", "rarity": Color("#8827ff"), "weight": 25 },
	{"name": "9", "rarity": Color("#eb4b4b"), "weight": 10 },
	{"name": "10", "rarity": Color("#4b69ff"), "weight": 65 },
	{"name": "11", "rarity": Color("#8827ff"), "weight": 25 },
	{"name": "12", "rarity": Color("#eb4b4b"), "weight": 10 }
	
]

var _last_tick_slot : int = -1 
var _spinning: bool = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	mask.clip_contents = true
	strip.add_theme_constant_override("seperation", int(card_spacing))
	hide()
	var spin_button := get_node_or_null("SpinButton") as Button
	if spin_button and not spin_button.pressed.is_connected(start_spin):
		spin_button.pressed.connect(start_spin)
	_style_spin_button()
	_style_center_marker()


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
	_prev_strip_x = strip.position.x
	var tween := create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_QUINT)
	tween.tween_property(strip, "position:x", target_x, spin_duration)
	tween.finished.connect(_on_spin_finished.bind(winner))


func _process(_delta: float) -> void:
	if not _spinning:
		return
	var slot_pitch := card_width + card_spacing
	var mask_center_x := mask.size.x * 0.5
	var center_offset := mask_center_x - strip. position.x
	var current_slot := int(floor(center_offset / slot_pitch))
	
	var speed_px_per_sec := absf(strip.position.x - _prev_strip_x) / maxf(_delta, 0.0001)
	_prev_strip_x = strip.position.x
	
	if current_slot != _last_tick_slot and current_slot >= 0:
		_last_tick_slot = current_slot
		if tick_sound != null and tick_sound.stream != null :
			var speed_ratio := clampf(speed_px_per_sec / 1800.0, 0.0, 1.0)
			tick_sound.pitch_scale = lerpf(min_tick_pitch, max_tick_pitch, speed_ratio) * randf_range( 0.97,1.03)
			tick_sound.play()
func _on_spin_finished(winner: Dictionary)-> void:
	_spinning = false
	var actual := _get_card_under_marker()
	var reward := actual if not actual.is_empty() else winner
	print("won: " ,reward.get("name", "Unknown"))
	LootChest_finished.emit(winner)


func _populate_strip(winner: Dictionary)-> void:
	for child in strip.get_children():
		strip.remove_child(child)
		child.queue_free()
	var card_h := maxf(mask.size.y - 16.0, 120.0)
	var pitch := card_width + card_spacing
	for i in range(total_card):
		var item := winner if i == winner_index else _pick_weighted_item()
		var rarity_color: Color = item["rarity"]
		var card := PanelContainer.new()
		card.set_meta("item_data", item)
		card.custom_minimum_size = Vector2(card_width, card_h)
		card.size = Vector2(card_width,card_h)
		card.position = Vector2(i * pitch, 8.0)
		card.pivot_offset = Vector2(card_width *0.5, card_h *0.5)
		
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#242832")
		style.border_color = rarity_color.lerp(Color.BLACK, 0.25)
		style.set_border_width_all(2)
		style.set_corner_radius_all(8)
		style.content_margin_left =0
		style.content_margin_bottom = 0
		style.content_margin_right =0
		style.content_margin_top =0
		card.add_theme_stylebox_override("panel", style)
		
		var rarity_bar := ColorRect.new()
		rarity_bar.color = item["rarity"]
		rarity_bar.custom_maximum_size = Vector2(0, 8)
		
		var label := Label.new()
		label.text = str((item["name"]))
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size",20)
		label.add_theme_color_override("font_color", Color("#f3f5f8"))
		var rarity_label := Label.new()
		rarity_label.text = _rarity_name(rarity_color)
		rarity_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rarity_label.add_theme_font_size_override("font_size", 12)
		rarity_label.add_theme_color_override("font_color", rarity_color.lightened(0.25))
		
		var vbox := VBoxContainer.new()
		vbox.add_theme_constant_override("seperation", 10)
		vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		vbox.add_child(rarity_bar)
		vbox.add_child(label)
		vbox.add_child(rarity_label)
		
		
		var tint_strip := ColorRect.new()
		tint_strip.color = Color(rarity_color.r, rarity_color.g, rarity_color.b, 0.16)
		tint_strip.size_flags_vertical = Control.SIZE_EXPAND_FILL
		tint_strip.add_child(vbox)
		card.add_child(tint_strip)
		strip.add_child(card)



func _rarity_name(c: Color)-> String:
	if c.r > 0.8 and c.g < 0.4:
		return "Mythic"
	if c.r > 0.4:
		return "Rare"
	return "COMMON"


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


func _get_card_under_marker() -> Dictionary:
	var marker_global_x := mask.global_position.x + (mask.size.x * 0.5)
	var best_card: Control = null
	var best_distance:= INF
	
	for child in strip.get_children():
		if not (child is Control):
			continue
		var card := child as Control
		var card_center_x := card.global_position.x + (card.size.x *0.5)
		var dist := absf(card_center_x - marker_global_x)
		if dist < best_distance:
			best_distance = dist
			best_card = card
	if best_card != null and best_card.has_meta("item_data"):
		return best_card.get_meta("item_data")
	return {}

func _style_spin_button()-> void:
	var btn := get_node_or_null("SpinButton") as Button
	if btn == null:
		return
	btn.text = "Open Loot Chest"
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#d99b26")
	normal.corner_radius_bottom_left = 6
	normal.corner_radius_bottom_right = 6
	normal.corner_radius_top_left = 6
	normal.corner_radius_top_right = 6
	normal.content_margin_bottom = 10
	normal.content_margin_left = 20
	normal .content_margin_right = 20
	normal.content_margin_top =10
	
	var hover := normal.duplicate()
	hover.bg_color = Color("#f0b43c")
	
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_color_override("font_color",Color("#14161a"))

func _style_center_marker()-> void:
	var marker := get_node_or_null("CenterMarker") as ColorRect
	if marker == null:
		return
	marker.color = Color("#ffcf40")
