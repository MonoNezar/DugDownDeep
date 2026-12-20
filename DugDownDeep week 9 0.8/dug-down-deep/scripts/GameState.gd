extends Node


var defeated_enemies: Dictionary = {}
var collected_golds: Dictionary = {}
var opened_chests: Dictionary = {}
func mark_enemy_defeated(enemy_id: String)-> void:
	if enemy_id.is_empty():
		return
	defeated_enemies[enemy_id]= true

func is_enemy_defeated(enemy_id: String)-> bool:
	return defeated_enemies.get(enemy_id, false)

func reset_level_enemies()-> void:
	defeated_enemies.clear()

func mark_gold_collected(gold_id: String)-> void:
	if gold_id.is_empty():
		return
	collected_golds[gold_id]= true

func is_gold_collected(gold_id: String)-> bool:
	return collected_golds.get(gold_id, false)

func mark_chest_opened(chest_id:String)-> void:
	if chest_id.is_empty():
		return
	opened_chests[chest_id] = true
func is_chest_opened(chest_id:String)-> bool:
	return opened_chests.get(chest_id, false)
