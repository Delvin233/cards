extends Node

@onready var card_manager: Node2D = $"../card_manager"
@onready var input_manager: Node2D = $"../input_manager"
@onready var end_turn_button: Button = $"../end_turn_button"
@onready var opponent_deck_node: Node2D = $"../opponent_deck"
@onready var player_deck: Node2D = $"../player_deck"
@onready var battle_timer: Timer = $"../battle_timer"
@onready var player_hand_node: Node2D = $"../player_hand"
@onready var opponent_hand_node: Node2D = $"../opponent_hand"
@onready var player_health_node: RichTextLabel = $"../player_health_node"
@onready var opponent_health_node: RichTextLabel = $"../opponent_health_node"
@onready var player_discard_pile: Node2D = $"../Player_discard_pile"
@onready var opponent_discard_pile: Node2D = $"../Opponent_discard_pile"

const CARD_SCALE_IN_SLOT: float = 0.18
const CARD_MOVE_SPEED: float = 0.2
const Z_INDEX_BEFORE_ATTACKING:int = 5
const Z_INDEX_AFTER_ATTACKING:int = 0
const STARTING_HEALTH: int = 20
const BATTLE_POS_OFFSET:float = 25.0

var empty_opponent_legend_card_slots: Array = []
var opponent_cards_on_battle_field: Array = []
var player_cards_on_battlefield: Array = []
var player_health: int
var opponent_health: int
var player_cards_that_attacked_this_turn: Array = []
var is_opponent_turn: bool = false
var opponent_discarded_cards: Array = []
var player_discarded_cards: Array = []

# var player_is_attacking: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	end_turn_button.pressed.connect(on_end_turn_button_pressed)

	battle_timer.one_shot = true
	battle_timer.wait_time = 1.0

	empty_opponent_legend_card_slots.append($"../opponent_slots/legend_slots/opponent_card_slot",)
	empty_opponent_legend_card_slots.append($"../opponent_slots/legend_slots/opponent_card_slot4",)
	empty_opponent_legend_card_slots.append($"../opponent_slots/legend_slots/opponent_card_slot5",)
	empty_opponent_legend_card_slots.append($"../opponent_slots/legend_slots/opponent_card_slot2",)
	empty_opponent_legend_card_slots.append($"../opponent_slots/legend_slots/opponent_card_slot3")

	player_health = STARTING_HEALTH
	player_health_node.text = str(player_health)

	opponent_health = STARTING_HEALTH
	opponent_health_node.text = str(opponent_health)
	pass # Replace with function body.

func wait_a_bit(wait_time: float) -> void:
	battle_timer.wait_time = wait_time
	battle_timer.start()
	await battle_timer.timeout
	pass

func opponent_turn() -> void:
	end_turn_button.disabled = true
	end_turn_button.visible = false

	# wait 1 second
	await wait_a_bit(1.0)

	# when the deck gets empty
	if opponent_deck_node.opponent_deck.size() != 0:
		opponent_deck_node.draw_card() # TODO: create the draw card function

		battle_timer.start()
		await battle_timer.timeout

	# end opponent's turn when the legnd cards slots are empty
	# and attack and direct attack logic
	if empty_opponent_legend_card_slots.size() != 0:
		# playing the opponent card
		# we'd await since we have a timer inside the function below... it has to finish
		await playing_card_on_opponent_turn()

	# try to attack
	if opponent_cards_on_battle_field.size() != 0:
		# we duplicate the variable so we dont touch the original one
		# and do any gimmicks needed on the duplicate
		var opponent_cards_on_battle_field_2 = opponent_cards_on_battle_field.duplicate()
		for card in opponent_cards_on_battle_field_2:
			if player_cards_on_battlefield.size() != 0:
				var player_card_to_attack = player_cards_on_battlefield.pick_random()
				await attack(card, player_card_to_attack, "opponent")
			else:
				await direct_attack(card, "opponent")


	# direct attack
	# reset player's draw limit, so he can draw another card
	end_opponent_turn()

func playing_card_on_opponent_turn() -> void:
	var opponent_hand = opponent_hand_node.opponent_hand
	# when the hand gets empty
	if opponent_hand.size() == 0:
		end_opponent_turn()
		return

	# slot to play the card
	var random_empty_opponent_card_slot: Node2D = empty_opponent_legend_card_slots.pick_random()
	# DEBUG:
	# print(random_empty_opponent_card_slot.name)
	# erase that slot from the array
	# TODO: remember to place it back when the card is destroyed from is slot
	empty_opponent_legend_card_slots.erase(random_empty_opponent_card_slot)

	# playing the higest attack card
	var highest_opponent_card_in_hand = opponent_hand[0]
	for card in opponent_hand:
		if card.attack >= highest_opponent_card_in_hand.attack:
			highest_opponent_card_in_hand = card

	# animate the selected card to the position with tweens
	var tween_position = get_tree().create_tween()
	tween_position.tween_property(
		highest_opponent_card_in_hand,
		"position",
		random_empty_opponent_card_slot.position,
		CARD_MOVE_SPEED
		)

	var tween_scale = get_tree().create_tween()
	tween_scale.tween_property(
		highest_opponent_card_in_hand,
		"scale",
		Vector2(CARD_SCALE_IN_SLOT, CARD_SCALE_IN_SLOT),
		CARD_MOVE_SPEED
		)
	#
	highest_opponent_card_in_hand.get_node("AnimationPlayer").play("card_flip")

	# remove the card from the hand
	opponent_hand_node.remove_card_from_hand(highest_opponent_card_in_hand)

	# the card has to know its in the slot
	# we could just reappend that slot after the card gets destroyed
	highest_opponent_card_in_hand.slot_where_card_is = random_empty_opponent_card_slot

	# after removing it from the hand, we place it in the cards on the battlefield array
	opponent_cards_on_battle_field.append(highest_opponent_card_in_hand)

	battle_timer.start()
	await battle_timer.timeout
	pass

func direct_damage_to_opponent_health(damage: int) -> void:
	opponent_health = max(0, opponent_health - damage)
	opponent_health_node.text = str(opponent_health)
	pass

func direct_attack(attacking_card: Node2D, attacker: String) -> void:
	# print("direct_attack")

	var new_pos_y: int
	if attacker == "opponent":
		new_pos_y = 890
	else:
		input_manager.inputs_disabled = true
		enable_end_turn_button(false)

		# player_is_attacking = true
		player_cards_that_attacked_this_turn.append(attacking_card)
		new_pos_y = 0

	attacking_card.z_index = Z_INDEX_BEFORE_ATTACKING

	var new_pos: Vector2 = Vector2(attacking_card.position.x, new_pos_y)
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
	if attacker == "opponent":
		player_health = max(0, player_health - attacking_card.attack)
		player_health_node.text = str(player_health)
	else:
		opponent_health = max(0, opponent_health - attacking_card.attack)
		opponent_health_node.text = str(opponent_health)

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

	# after the direct attack ends
	if attacker == "player":
		if attacking_card.magic_ability_script:
			await attacking_card.magic_ability_script.trigger_magic_or_ability(
				self, attacking_card, input_manager, "after_attack")

		input_manager.inputs_disabled = false
		enable_end_turn_button(true)

		end_turn_button.disabled = false
		end_turn_button.visible = true

func attack(attacking_card: Node2D, defending_card: Node2D, attacker: String) -> void:
	if attacker == "player":
		end_turn_button.disabled = true
		end_turn_button.visible = false

		# player_is_attacking = true
		input_manager.inputs_disabled = true
		enable_end_turn_button(false)

		card_manager.selected_legend = null
		player_cards_that_attacked_this_turn.append(attacking_card)

	# print("attack")
	attacking_card.z_index = 5
	var new_pos: Vector2 = Vector2(
		defending_card.position.x, defending_card.position.y + BATTLE_POS_OFFSET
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
		# print("death of a card :(")
		destroy_card(attacking_card, attacker)
		card_was_destroyed = true
	if defending_card.health == 0:
		# print("death of a card :(")
		if attacker == "player":
			destroy_card(defending_card, "opponent")
		else:
			destroy_card(defending_card, "player")

		card_was_destroyed = true

	if card_was_destroyed == true:
		await wait_a_bit(1.0)

	# after the attack ends
	if attacker == "player":
		if attacking_card.magic_ability_script:
			await attacking_card.magic_ability_script.trigger_magic_or_ability(
				self, attacking_card, input_manager, "after_attack")

		input_manager.inputs_disabled = false
		enable_end_turn_button(true)

		end_turn_button.disabled = false
		end_turn_button.visible = true
	pass

func opponent_card_selected(defending_card: Node2D) -> void:
	var attacking_card: Node2D = card_manager.selected_legend
	if attacking_card:
			if defending_card in opponent_cards_on_battle_field:
				# if player_is_attacking == false:
					input_manager.inputs_disabled = true
					enable_end_turn_button(false)

					card_manager.selected_legend = null
					attack(attacking_card, defending_card, "player")
					pass
	pass

func destroy_card(card: Node2D, card_owner: String) -> void:
	var new_pos:Vector2
	card.defeated = true

	if card_owner == "player":
		card.get_node("Area2D/CollisionShape2D").disabled = true
		new_pos = player_discard_pile.position
		if card in player_cards_on_battlefield:
			player_cards_on_battlefield.erase(card)
		card.slot_where_card_is.get_node("Area2D/CollisionShape2D").disabled = false

		card.get_node("card_shadow").visible = false
	else:
		new_pos = opponent_discard_pile.position
		if card in opponent_cards_on_battle_field:
			opponent_cards_on_battle_field.erase(card)
		# HACK: re adding the empty slot
		if card.slot_where_card_is and not card.slot_where_card_is in empty_opponent_legend_card_slots:
			empty_opponent_legend_card_slots.append(card.slot_where_card_is)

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
	is_opponent_turn = true
	card_manager.unselect_selected_legend()

	for card in player_cards_that_attacked_this_turn:
		if card.magic_ability_script:
			card.magic_ability_script.end_turn_reset()

	player_cards_that_attacked_this_turn = []
	opponent_turn()
	pass

func end_opponent_turn() -> void:
	player_deck.reset_draw()
	card_manager.reset_legend_card_played()

	is_opponent_turn = false
	end_turn_button.disabled = false
	end_turn_button.visible = true
	pass

func enable_end_turn_button(is_enabled: bool) -> void:
	if is_enabled:
		end_turn_button.disabled = false
		end_turn_button.visible = true
	else:
		end_turn_button.disabled = true
		end_turn_button.visible = false
	pass
