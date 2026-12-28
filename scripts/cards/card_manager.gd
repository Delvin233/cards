extends Node2D

@onready var player_hand: Node2D = $"../player_hand"
@onready var input_manager: Node2D = $"../input_manager"
@onready var battle_manager: Node = $"../battle_manager"

const CARD_COLLISION_MASK: int = 1
const CARD_COLLISION_MASK_SLOT: int = 2
const DEFAULT_CARD_MOVEMENT_SPEED: float = 0.1
const CARD_SCALE_BIGGER:float = 0.28
const CARD_SCALE_SMALLER: float = 0.25
const CARD_SCALE_IN_SLOT: float = 0.18
# const ANGLE_X_MAX: float = 2.2
# const ANGLE_Y_MAX: float = 2.2
const MAX_OFFSET_SHADOW: float = 100.0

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
		card_shadow_effect(card_being_dragged, _delta)
	pass

# NOTE: Moved ot an input manager  script.. left here for legace referencing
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
		# d2_perspective(card)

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

func punchy_effect(card: Node2D, hovered: bool) -> void:
	if card.slot_where_card_is:
		return
	if hovered:
		var tween_scale = get_tree().create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
		tween_scale.tween_property(
			card,
			"scale",
			Vector2(CARD_SCALE_BIGGER,CARD_SCALE_BIGGER),
			0.55
			)
	else:
		var tween_scale = get_tree().create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
		tween_scale.tween_property(
			card,
			"scale",
			Vector2(CARD_SCALE_SMALLER,CARD_SCALE_SMALLER),
			0.55
			)
	pass

func highlight_card(card, hovered: bool) -> void:
	if card.slot_where_card_is:
		return

	if hovered == true:
		# card.scale = Vector2(CARD_SCALE_BIGGER, CARD_SCALE_BIGGER)
		card.z_index = 2

	# Punchy effect on
		var tween_scale = get_tree().create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
		tween_scale.tween_property(
			card,
			"scale",
			Vector2(CARD_SCALE_BIGGER,CARD_SCALE_BIGGER),
			0.55
			)

	else:
		# card.scale = Vector2(CARD_SCALE_SMALLER, CARD_SCALE_SMALLER)
		card.z_index = 1

		# Punchy effect off
		var tween_scale = get_tree().create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
		tween_scale.tween_property(
			card,
			"scale",
			Vector2(CARD_SCALE_SMALLER,CARD_SCALE_SMALLER),
			0.55
			)
	pass

# func on_gui_input(event: InputEvent, card: Node2D) -> void:
# func d2_perspective(card: Node2D) -> void:
# 	# Mouse position
# 	var mouse_pos = get_local_mouse_position()

# 	# Lerping and Rotating
# 	var lerp_val_x: float= remap(mouse_pos.x, 0.0, card.scale.x, 0, 1)
# 	var lerp_val_y: float= remap(mouse_pos.y, 0.0, card.scale.y, 0, 1)

# 	var rot_x: float = rad_to_deg(lerp_angle(-ANGLE_X_MAX, ANGLE_X_MAX, lerp_val_x))
# 	var rot_y: float = rad_to_deg(lerp_angle(ANGLE_Y_MAX, -ANGLE_Y_MAX, lerp_val_y))

# 	card.get_node("card_image").material.set_shader_parameter("x_rot", rot_y)
# 	card.get_node("card_image").material.set_shader_parameter("y_rot", rot_x)



	pass

func start_drag(card):
	card_being_dragged = card
	card.scale = Vector2(0.28, 0.28)

	# Card shadows during dragging
	card.get_node("card_shadow").visible = true
	pass

func end_drag():
	# card_being_dragged.scale = Vector2(0.25, 0.25)

	# check for a card slot
	var card_slot_found = raycast_check_for_card_slot()
	if card_slot_found and not card_slot_found.card_in_slot:
		# check the type of the card
		if card_being_dragged.card_type == card_slot_found.card_slot_type:
			if card_being_dragged.card_type == "legend" and played_legend_card_this_turn:
				player_hand.add_card_to_hand(card_being_dragged, DEFAULT_CARD_MOVEMENT_SPEED)
				card_being_dragged = null
				return

			card_being_dragged.scale = Vector2(CARD_SCALE_IN_SLOT, CARD_SCALE_IN_SLOT)
			card_being_dragged.slot_where_card_is = card_slot_found
			card_being_dragged.z_index = -1
			is_hovering_over_card = false

			card_being_dragged.get_node("card_shadow").visible = false

			player_hand.remove_card_from_hand(card_being_dragged)
			card_being_dragged.position = card_slot_found.position
			card_slot_found.card_in_slot = true

			card_slot_found.get_node("Area2D/CollisionShape2D").disabled = true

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
	card_being_dragged.get_node("card_shadow").visible = false
	card_being_dragged = null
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
		if battle_manager.is_opponent_turn:
			return
		if card in battle_manager.player_cards_that_attacked_this_turn:
			return
		if card.card_type != "legend":
			return
		# check if opponent has a card, if not attack else direct attack
		if battle_manager.opponent_cards_on_battle_field.size() == 0:
			battle_manager.direct_attack(card, "player")
		else:
			select_card_for_attack(card)
	else:
		start_drag(card)
	pass

func card_shadow_effect(card: Node2D, _delta: float) -> void:
	var center: Vector2 = get_viewport_rect().size/ 2.0
	var distance: float = card.global_position.x - center.x

	card.get_node("card_shadow").position.x = lerp(
		0.0,
		-sign(distance) * MAX_OFFSET_SHADOW,
		abs(distance/center.x)
		)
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
