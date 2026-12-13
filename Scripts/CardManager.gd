extends Node2D

const COLLISION_MASK_CARD = 1
const COLLISION_MASK_CARD_SLOT = 2
const UNIT_SCENE = preload("res://Scenes/Unit.tscn")

var card_dragged
var drag_offset = Vector2.ZERO
var screen_size
var is_hovering_on_card
var player_hand_reference

func _ready() -> void:
	screen_size = get_viewport_rect().size
	player_hand_reference = $"../PlayerHand"


func _process(delta: float) -> void:
	if card_dragged:
		var mouse_pos = get_global_mouse_position() + drag_offset
		card_dragged.global_position = mouse_pos.clamp(Vector2.ZERO, screen_size)


func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var card = raycast_card_checker()
			if card:
				start_drag(card)
		else:
			if card_dragged:
				finish_drag()


func start_drag(card):
	card_dragged = card
	card.scale = Vector2(1.05, 1.05)
	drag_offset = card.global_position - get_global_mouse_position()


func finish_drag():
	var card = card_dragged
	card_dragged = null
	card.scale = Vector2(1, 1)
	var slot = raycast_slot_checker()
	if slot and not slot.unit_in_slot:
		spawn_unit(card, slot)
	else:
		player_hand_reference.add_card_to_hand(card)


func spawn_unit(card, slot):
	var unit = UNIT_SCENE.instantiate()
	unit.setup(card)
	slot.add_child(unit)
	slot.unit_in_slot = true
	card.get_node("Area2D/CollisionShape2D").disabled = true
	is_hovering_on_card = false
	player_hand_reference.remove_card_from_hand(card)
	card.queue_free()


func connect_card_signals(card):
	card.connect("hovered", on_card_hovered)
	card.connect("hovered_off", on_card_hovered_off)


func on_card_hovered(card):
	if !is_hovering_on_card:
		is_hovering_on_card = true
		highlight_card(card, true)


func on_card_hovered_off(card):
	if !card_dragged:
		highlight_card(card, false)
		var new_card_hovered = raycast_card_checker()
		if new_card_hovered and not new_card_hovered.is_queued_for_deletion():
			highlight_card(new_card_hovered, true)
		else:
			is_hovering_on_card = false


func highlight_card(card, hovered):
	if hovered:
		card.scale = Vector2(1.05, 1.05)
		card.z_index = 2
	else:
		card.scale = Vector2(1, 1)
		card.z_index = 1


func raycast_slot_checker():
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = COLLISION_MASK_CARD_SLOT
	var result = space_state.intersect_point(parameters)
	if result.size() > 0:
		return result[0].collider.get_parent()
	return null
 	

func raycast_card_checker():
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = COLLISION_MASK_CARD
	var result = space_state.intersect_point(parameters)
	if result.size() > 0:
		return get_highest_card(result)
	return null


func get_highest_card(cards):
	var highest_z_card = cards[0].collider.get_parent()
	var highest_z_index = highest_z_card.z_index
	
	for i in range(1, cards.size()):
		var current_card = cards[i].collider.get_parent()
		var higher = current_card.z_index > highest_z_index
		var on_top = current_card.z_index == highest_z_index \
				and current_card.get_index() > highest_z_card.get_index()
		
		if higher or on_top:
			highest_z_card = current_card
			highest_z_index = current_card.z_index
		
		if current_card.z_index > highest_z_index:
			highest_z_card = current_card
			highest_z_index = current_card.z_index
	return highest_z_card
