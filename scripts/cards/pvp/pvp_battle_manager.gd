extends Node

@onready var card_manager: Node2D = $"../card_manager"
@onready var input_manager: Node2D = $"../input_manager"
@onready var player_deck: Node2D = $"../player_deck"
@onready var battle_timer: Timer = $"../battle_timer"
@onready var player_hand_node: Node2D = $"../player_hand"
@onready var player_health_node: RichTextLabel = $"../player_health_node"
@onready var player_discard_pile: Node2D = $"../Player_discard_pile"
@onready var end_turn_button: Button = $"../end_turn_button"

const CARD_SCALE_IN_SLOT: float = 0.18
const CARD_MOVE_SPEED: float = 0.2
const Z_INDEX_BEFORE_ATTACKING:int = 5
const Z_INDEX_AFTER_ATTACKING:int = 0
const STARTING_HEALTH: int = 10
const BATTLE_POS_OFFSET:float = 25.0

var opponent_cards_on_battle_field: Array = []
var player_cards_on_battlefield: Array = []
var player_health: int
var opponent_health: int
var player_cards_that_attacked_this_turn: Array = []
var opponent_discarded_cards: Array = []
var player_discarded_cards: Array = []

# var player_is_attacking: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	end_turn_button.pressed.connect(on_end_turn_button_pressed)

	battle_timer.one_shot = true
	battle_timer.wait_time = 1.0
	pass # Replace with function body.

func wait_a_bit(wait_time: float) -> void:
	battle_timer.wait_time = wait_time
	battle_timer.start()
	await battle_timer.timeout
	pass

func direct_damage_to_opponent_health(damage: int) -> void:
	opponent_health = max(0, opponent_health - damage)
	pass

func direct_attack(attacking_card: Node2D,) -> void:
	# print("direct_attack")
	input_manager.inputs_disabled = true
	enable_end_turn_button(false)

	# player_is_attacking = true
	player_cards_that_attacked_this_turn.append(attacking_card)

	var player_id = multiplayer.get_unique_id()
	#rpc
	rpc("direct_attack_here_and_for_clients_opponent", player_id, str(attacking_card.name))
	await direct_attack_here_and_for_clients_opponent(player_id, str(attacking_card.name))

	# after the direct attack ends
	if attacking_card.magic_ability_script:
		await attacking_card.magic_ability_script.trigger_magic_or_ability(
			self, attacking_card, input_manager, "after_attack")

	input_manager.inputs_disabled = false
	enable_end_turn_button(true)

	end_turn_button.disabled = false
	end_turn_button.visible = true

#rpc
@rpc("any_peer")
func direct_attack_here_and_for_clients_opponent(player_id, attacking_card_name) -> void:
	var attacking_card: Node2D
	var attack_pos_y: float

	if multiplayer.get_unique_id() == player_id:
		attacking_card = card_manager.get_node(attacking_card_name)
		attack_pos_y = 0
		pass
	else:
		attacking_card = get_parent().get_parent().get_node(
					"opponent_field/card_manager/" + attacking_card_name)
		attack_pos_y = 1080.0
		pass

	var new_pos: Vector2 = Vector2(attacking_card.position.x, attack_pos_y)
	attacking_card.z_index = Z_INDEX_BEFORE_ATTACKING

	# tweening to attack
	var tween_position = get_tree().create_tween()
	tween_position.tween_property(
		attacking_card,
		"position",
		new_pos,
		CARD_MOVE_SPEED
		)
	await wait_a_bit(0.5)

	# dealing damage
	if multiplayer.get_unique_id() == player_id:
		opponent_health = max(0, opponent_health - attacking_card.attack)
		get_parent().get_parent().get_node("opponent_field/opponent_health_node").text = str(opponent_health)
	else:
		player_health = max(0, player_health - attacking_card.attack)
		player_health_node.text = str(player_health)

	# tweening after attack
	var tween_position_2 = get_tree().create_tween()
	tween_position_2.tween_property(
		attacking_card,
		"position",
		attacking_card.slot_where_card_is.position,
		CARD_MOVE_SPEED
		)
	attacking_card.z_index = Z_INDEX_AFTER_ATTACKING
	await wait_a_bit(0.5)

	pass

func attack(attacking_card: Node2D, defending_card: Node2D) -> void:
	end_turn_button.disabled = true
	end_turn_button.visible = false

	# player_is_attacking = true
	input_manager.inputs_disabled = true
	enable_end_turn_button(false)

	card_manager.selected_legend = null
	player_cards_that_attacked_this_turn.append(attacking_card)

	#rpc
	var player_id = multiplayer.get_unique_id()
	attack_here_and_for_client_opponent(
							player_id,
							str(attacking_card.name),
							str(defending_card.name)
							)
	rpc(
							"attack_here_and_for_client_opponent",
							player_id, str(attacking_card.name),
							str(defending_card.name)
		)

	# print("attack")

	# after the attack ends
	if attacking_card.magic_ability_script:
		await attacking_card.magic_ability_script.trigger_magic_or_ability(
			self, attacking_card, input_manager, "after_attack")

	input_manager.inputs_disabled = false
	enable_end_turn_button(true)

	end_turn_button.disabled = false
	end_turn_button.visible = true
	pass

#rpc
@rpc("any_peer")
func attack_here_and_for_client_opponent(player_id, attacking_card_name, defending_card_name) -> void:
	var attacking_card: Node2D
	var defending_card: Node2D
	var y_offset: float

	if multiplayer.get_unique_id() == player_id:
		attacking_card = card_manager.get_node(attacking_card_name)
		defending_card = get_parent().get_parent().get_node(
					"opponent_field/card_manager/" + defending_card_name)
		y_offset = BATTLE_POS_OFFSET
	else:
		attacking_card = get_parent().get_parent().get_node(
					"opponent_field/card_manager/" + attacking_card_name)
		defending_card = card_manager.get_node(defending_card_name)
		y_offset -= BATTLE_POS_OFFSET


	attacking_card.z_index = 5

	var new_pos: Vector2 = Vector2(
						defending_card.position.x,
						defending_card.position.y + y_offset
				)

	# tweening to attack
	var tween_position = get_tree().create_tween()
	tween_position.tween_property(
		attacking_card,
		"position",
		new_pos,
		CARD_MOVE_SPEED
		)
	await wait_a_bit(0.5)

	# tweening after attack
	var tween_position_2 = get_tree().create_tween()
	tween_position_2.tween_property(
		attacking_card,
		"position",
		attacking_card.slot_where_card_is.position,
		CARD_MOVE_SPEED
		)

	# dealing damage
	defending_card.health = max(0, defending_card.health - attacking_card.attack)
	defending_card.get_node("health").text = str(defending_card.health)

	# you both lose health lol
	attacking_card.health = max(0, attacking_card.health - defending_card.attack)
	attacking_card.get_node("health").text = str(attacking_card.health)

	await wait_a_bit(1.0)
	attacking_card.z_index = 0

	var card_was_destroyed: bool = false
	# destroy the cards if their health is 0
	if attacking_card.health == 0:
		if multiplayer.get_unique_id() == player_id:
			destroy_card(attacking_card, "player")
		else:
			destroy_card(attacking_card, "opponent")
		card_was_destroyed = true

	if defending_card.health == 0:
		# print("death of a card :(")
		if multiplayer.get_unique_id() == player_id:
			destroy_card(defending_card, "opponent")
		else:
			destroy_card(defending_card, "player")

		card_was_destroyed = true

	if card_was_destroyed == true:
		await wait_a_bit(1.0)
	pass

func opponent_card_selected(defending_card: Node2D) -> void:
	var attacking_card: Node2D = card_manager.selected_legend
	if attacking_card:
			if defending_card in opponent_cards_on_battle_field:
				# if player_is_attacking == false:
					input_manager.inputs_disabled = true
					enable_end_turn_button(false)

					card_manager.selected_legend = null
					attack(attacking_card, defending_card,)
					pass
	pass

func destroy_card(card: Node2D, card_owner: String) -> void:
	var new_pos:Vector2

	if card_owner == "player":
		card.get_node("Area2D/CollisionShape2D").disabled = true
		new_pos = player_discard_pile.position
		if card in player_cards_on_battlefield:
			player_cards_on_battlefield.erase(card)
		card.slot_where_card_is.get_node("Area2D/CollisionShape2D").disabled = false
	else:
		new_pos = get_parent().get_parent().get_node("opponent_field/Opponent_discard_pile").position
		if card in opponent_cards_on_battle_field:
			opponent_cards_on_battle_field.erase(card)

	card.defeated = true
	# would be nice to show the newest card that got destroyed at the top...
	card.z_index = 1
	if card_owner == "player":
		player_discarded_cards.append(card)
	else:
		opponent_discarded_cards.append(card)
	for i in player_discarded_cards:
		card.z_index += 1
	for i in opponent_discarded_cards:
		card.z_index += 1


	# making the slot where the card is false
	# oh my days... the card, the slot where the card is and in the slot script,
	# the bool to check if a card is in a slot
	card.slot_where_card_is.card_in_slot = false
	card.slot_where_card_is = null

	# animate the selected card to the position with tweens
	var tween_position = get_tree().create_tween()
	tween_position.tween_property(
		card,
		"position",
		new_pos,
		CARD_MOVE_SPEED
		)
	# move the card to the discard pile
	# do logic for removing card from slots
	pass

func on_end_turn_button_pressed() -> void:
	enable_end_turn_button(true)
	input_manager.inputs_disabled = true

	card_manager.unselect_selected_legend()

	for card in player_cards_that_attacked_this_turn:
		if card.magic_ability_script:
			card.magic_ability_script.end_turn_reset()

	player_cards_that_attacked_this_turn = []

	# we'd call the function to change turns in the match
	# rpc
	rpc("change_turn")
	pass

#rpc
@rpc("any_peer")
func change_turn() -> void:
	player_deck.reset_draw()
	card_manager.reset_legend_card_played()

	enable_end_turn_button(true)
	input_manager.inputs_disabled = false
	pass

func enable_end_turn_button(is_enabled: bool) -> void:
	if is_enabled:
		end_turn_button.disabled = false
		end_turn_button.visible = true
	else:
		end_turn_button.disabled = true
		end_turn_button.visible = false
	pass
