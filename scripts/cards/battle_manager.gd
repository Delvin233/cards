extends Node

@onready var card_manager: Node2D = $"../card_manager"
@onready var end_turn_button: Button = $"../end_turn_button"
@onready var opponent_deck_node: Node2D = $"../opponent_deck"
@onready var player_deck: Node2D = $"../player_deck"
@onready var battle_timer: Timer = $"../battle_timer"
@onready var player_hand_node: Node2D = $"../player_hand"
@onready var opponent_hand_node: Node2D = $"../opponent_hand"

var empty_opponent_legend_card_slots: Array = []
const CARD_SCALE_IN_SLOT: float = 0.18
const CARD_MOVE_SPEED: float = 0.2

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
	pass # Replace with function body.

func opponent_turn() -> void:
	end_turn_button.disabled = true
	end_turn_button.visible = false

	# wait 1 second
	battle_timer.start()
	await battle_timer.timeout

	# when the deck gets empty
	if opponent_deck_node.opponent_deck.size() != 0:
		opponent_deck_node.draw_card() # TODO: create the draw card function

		battle_timer.start()
		await battle_timer.timeout

	# end opponent's turn when the legnd cards slots are empty
	# whats even the point of this lol
	if empty_opponent_legend_card_slots.size() == 0:
		end_opponent_turn()
		return

	# playing the opponent card
	# we'd await since we have a timer inside the function below... it has to finish
	await playing_card_on_opponent_turn()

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
	print(random_empty_opponent_card_slot.name)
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

	battle_timer.start()
	await battle_timer.timeout
	pass

func on_end_turn_button_pressed() -> void:
	opponent_turn()
	pass

func end_opponent_turn() -> void:
	player_deck.reset_draw()
	card_manager.reset_legend_card_played()

	end_turn_button.disabled = false
	end_turn_button.visible = true
	pass
