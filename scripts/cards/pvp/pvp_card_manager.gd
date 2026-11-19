extends Node2D

@onready var player_hand: Node2D = $"../player_hand"
@onready var input_manager: Node2D = $"../input_manager"
@onready var battle_manager: Node = $"../battle_manager"
@onready var player_slots: Node = $"../player_slots"
@onready var legend_slots: Node = $"../player_slots/legend_slots"
@onready var magic_slots: Node = $"../player_slots/magic_slots"

const CARD_COLLISION_MASK: int = 1
const CARD_COLLISION_MASK_SLOT: int = 2
const DEFAULT_CARD_MOVEMENT_SPEED: float = 0.1
const CARD_SCALE_BIGGER:float = 0.4
const CARD_SCALE_SMALLER: float = 0.25
const CARD_SCALE_IN_SLOT: float = 0.18

var card_being_dragged: Node2D
var screen_size: Vector2
var is_hovering_over_card: bool
var played_legend_card_this_turn: bool = false
var selected_legend: Node2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_size = get_viewport_rect().size
	input_manager.connect("LeftMouseReleased", on_left_mouse_button_released)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if card_being_dragged:
		var mouse_pos = get_global_mouse_position()
		# card_being_dragged.position = mouse_pos
		card_being_dragged.position = Vector2(
			clamp(mouse_pos.x,0,screen_size.x),
			clamp(mouse_pos.y,0,screen_size.y)
			)
	pass

# func _input(event: InputEvent) -> void:
# 	if event is InputEventMouseButton and event.button_index ==  MOUSE_BUTTON_LEFT:
# 		if event.is_pressed():
# 			# print("clicked")
# 			var card = raycast_check_for_card()
# 			if card:
# 				# card_being_dragged = card
# 				start_drag(card)
# 		else:
# 			if card_being_dragged:
# 				end_drag()
				# print("released")

func raycast_check_for_card():
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas= true
	parameters.collision_mask = CARD_COLLISION_MASK

	var result = space_state.intersect_point(parameters)
	if result.size() > 0:
		# print(result)
		# return result[0].collider.get_parent()
		return get_card_with_highest_z_index(result)
	return null

func raycast_check_for_card_slot():
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas= true
	parameters.collision_mask = CARD_COLLISION_MASK_SLOT

	var result = space_state.intersect_point(parameters)
	if result.size() > 0:
		# print(result)
		# return result[0].collider.get_parent()
		return result[0].collider.get_parent()
	return null

# Handling hovers
func connect_card_signals(card):
	card.connect("Hovered", on_hovered_over_card)
	card.connect("HoveredOff", on_hovered_off_card)

func on_hovered_over_card(card):
	if card.slot_where_card_is:
		return

	if !is_hovering_over_card:
		is_hovering_over_card = true
		highlight_card(card, true)
	pass

func on_hovered_off_card(card: Node2D):
	if !card.defeated:
		if !card.slot_where_card_is and !card_being_dragged:
			highlight_card(card, false)

			var new_card_hovered = raycast_check_for_card()

			# handling stacking
			if new_card_hovered:
				highlight_card(new_card_hovered, true)
			else:
				is_hovering_over_card = false
	pass

func highlight_card(card, hovered: bool) -> void:
	if card.slot_where_card_is:
		return

	if hovered == true:
		card.scale = Vector2(CARD_SCALE_BIGGER, CARD_SCALE_BIGGER)
		card.z_index = 2
	else:
		card.scale = Vector2(CARD_SCALE_SMALLER, CARD_SCALE_SMALLER)
		card.z_index = 1
	pass

func start_drag(card):
	card_being_dragged = card
	card.scale = Vector2(0.28, 0.28)
	pass

func end_drag():
	card_being_dragged.scale = Vector2(0.25, 0.25)

	# check for a card slot
	var card_slot_found = raycast_check_for_card_slot()
	if card_slot_found and not card_slot_found.card_in_slot:
		# check the type of the card
		if card_being_dragged.card_type == card_slot_found.card_slot_type:
			if card_being_dragged.card_type == "legend":
				if played_legend_card_this_turn:
					player_hand.add_card_to_hand(card_being_dragged, DEFAULT_CARD_MOVEMENT_SPEED)
					card_being_dragged = null
					return

			# rpc logic similar to how it was done in pvp_player_deck script
			var player_id = multiplayer.get_unique_id()
			play_card_here_and_for_client_opponent(
				player_id, str(card_being_dragged.name), str(card_slot_found.name))
			rpc("play_card_here_and_for_client_opponent", player_id,
				str(card_being_dragged.name), str(card_slot_found.name))




			# setting it back to true so we indeed can play one one legend per turn
			if card_being_dragged.card_type == "legend":
				battle_manager.player_cards_on_battlefield.append(card_being_dragged)
				played_legend_card_this_turn = true

			# ability for both legend and magic cards
			if card_being_dragged.magic_ability_script:
				card_being_dragged.magic_ability_script.trigger_magic_or_ability(
					battle_manager,
					card_being_dragged,
					input_manager,
					"on_card_placed" # card placed since  it'd take effect after we drop the card
					# in the slot
					)

			card_being_dragged = null
			return
	player_hand.add_card_to_hand(card_being_dragged, DEFAULT_CARD_MOVEMENT_SPEED)
	card_being_dragged = null
	pass

@rpc("any_peer")
func play_card_here_and_for_client_opponent(player_id, card_name: String, card_slot_name: String) -> void:
	var card
	var card_slot

	# what we need "locally", or what the person playing needs to see or happen
	if multiplayer.get_unique_id() == player_id:
		card = get_node(card_name)
		if card.card_type == "legend":
			card_slot = legend_slots.get_node(card_slot_name)
		else:
			card_slot = magic_slots.get_node(card_slot_name)

		print(card)

		is_hovering_over_card = false
		player_hand.remove_card_from_hand(card_being_dragged)

		card.position = card_slot.position
		card_slot.get_node("Area2D/CollisionShape2D").disabled = true
	else:
		# WARN: some card nodes cant be found
		# card = get_parent().get_parent().get_node("opponent_field/card_manager/" + card_name)
		card = get_parent().get_parent().get_node("opponent_field/" + card_name)

		var opponent_field_reference = get_parent().get_parent().get_node("opponent_field")
		if card.card_type == "legend":
			card_slot = get_parent().get_parent().get_node(
							"opponent_field/opponent_slots/legend_slots/" + card_slot_name)
		else:
			card_slot = get_parent().get_parent().get_node(
							"opponent_field/opponent_slots/magic_slots/" + card_slot_name)

		# has to happpen for opponent as well "visually" at least
		print(card_name)
		card_slot.card_in_slot = true
		opponent_field_reference.get_node("opponent_hand").remove_card_from_hand(card)
		# add a tween so the card doesnt look like it just appeared on the opponent board
		var tween_position = get_tree().create_tween()
		tween_position.tween_property(
							card,
							"position",
							card_slot.position,
							DEFAULT_CARD_MOVEMENT_SPEED
							)
		# give the flip animation
		card.get_node("AnimationPlayer").play("card_flip")

		battle_manager.opponent_cards_on_battle_field.append(card)


	# what everyone has to see happen
	card.scale = Vector2(CARD_SCALE_IN_SLOT, CARD_SCALE_IN_SLOT)
	card.z_index = -1
	card.slot_where_card_is = card_slot
	pass

func get_card_with_highest_z_index(cards):
	# assume the first card has the highest z index
	var highest_z_card = cards[0].collider.get_parent()
	var highest_z_index = highest_z_card.z_index

	# loop through all cards for highest z index
	for i in range(1, cards.size()):
		var current_card = cards[i].collider.get_parent()
		if current_card.z_index > highest_z_index:
			highest_z_card = current_card
			highest_z_index = current_card.z_index
	return highest_z_card

func card_clicked(card: Node2D) -> void:
	if card.slot_where_card_is:
		if card in battle_manager.player_cards_that_attacked_this_turn:
			return
		if card.card_type != "legend":
			return
		# check if opponent has a card, if not attack else direct attack
		if battle_manager.opponent_cards_on_battle_field.size() == 0:
			battle_manager.direct_attack(card)
		else:
			select_card_for_attack(card)
	else:
		start_drag(card)
	pass

func select_card_for_attack(card) -> void:
	if selected_legend:
		# TODO: create the damn SELECTED_OFFSET constant
		if selected_legend == card:
			selected_legend.position.y += 20
			selected_legend = null
		else:
			selected_legend.position.y += 20
			selected_legend = card
			selected_legend.position.y -= 20
	else:
		selected_legend = card
		selected_legend.position.y -= 20
	pass

func unselect_selected_legend() -> void:
	if selected_legend:
		selected_legend.position.y += 20
		selected_legend = null
	pass

func on_left_mouse_button_released() -> void:
	if card_being_dragged:
		end_drag()
	pass

func reset_legend_card_played() -> void:
	played_legend_card_this_turn = false
	pass
