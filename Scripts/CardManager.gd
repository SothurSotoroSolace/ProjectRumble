extends Node2D

const COLLISION_MASK_CARD = 1

var card_dragged
var screen_size
var is_hovering_on_card


func _ready() -> void:
	screen_size = get_viewport_rect().size


func _process(delta: float) -> void:
	if card_dragged:
		var mouse_pos = get_global_mouse_position()
		card_dragged.position = Vector2(clamp(mouse_pos.x, 0, screen_size.x),
			clamp(mouse_pos.y, 0, screen_size.y))


func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var card = raycast_checker()
			if card:
				start_drag(card)
		else:
			if card_dragged:
				finish_drag()


func start_drag(card):
	card_dragged = card
	card.scale = Vector2(1, 1)


func finish_drag():
	card_dragged.scale = Vector2(1.05, 1.05)
	card_dragged = null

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
		var new_card_hovered = raycast_checker()
		if new_card_hovered:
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


func raycast_checker():
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = COLLISION_MASK_CARD
	var result = space_state.intersect_point(parameters)
	if result.size() > 0:
		#return result[0].collider.get_parent()
		return get_highest_card(result)
	return null


func get_highest_card(cards):
	var highest_z_card = cards[0].collider.get_parent()
	var highest_z_index = highest_z_card.z_index
	
	for i in range(1, cards.size()):
		var current_card = cards[i].collider.get_parent()
		if current_card.z_index > highest_z_index:
			highest_z_card = current_card
			highest_z_index = current_card.z_index
	return highest_z_card
