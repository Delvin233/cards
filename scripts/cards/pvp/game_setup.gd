extends Node2D

@onready var player_health_node: RichTextLabel = $player_health_node
@onready var card_manager: Node2D = $card_manager
@onready var player_hand: Node2D = $player_hand
@onready var input_manager: Node2D = $input_manager
@onready var player_deck: Node2D = $player_deck
@onready var battle_manager: Node = $battle_manager
@onready var end_turn_button: Button = $end_turn_button
@onready var battle_timer: Timer = $battle_timer
@onready var player_discard_pile: Node2D = $Player_discard_pile

const STARTING_HEALTH: int = 10

func host_setup() -> void:
	# set player and opponent health
	player_health_node.text = str(STARTING_HEALTH)
	# since both player and opponent are instantiated in the pvp scene, we can grab it there
	get_parent().get_node("opponent_field/opponent_health_node").text = str(STARTING_HEALTH)

	battle_manager.player_health = STARTING_HEALTH
	battle_manager.opponent_health = STARTING_HEALTH

	# set initial deck set and draw the initial cards
	# TODO: create the deck size function in the opponent deck
	get_parent().get_node("opponent_field/opponent_deck").deck_size = 8
	get_parent().get_node("opponent_field/opponent_deck/RichTextLabel").text = "8"

	await player_deck.draw_initial_hand() # TODO: create the function in the pvp player deck script

	# enable the end_turn button
	# for the host since he plays first
	# would be nice if it was random*
	end_turn_button.disabled = false
	end_turn_button.visible = true

	# enable inputs
	input_manager.inputs_disabled = false
	pass

func client_setup() -> void:
	# set player and opponent health
	player_health_node.text = str(STARTING_HEALTH)
	# since both player and opponent are instantiated in the pvp scene, we can grab it there
	get_parent().get_node("opponent_field/opponent_health_node").text = str(STARTING_HEALTH)

	battle_manager.player_health = STARTING_HEALTH
	battle_manager.opponent_health = STARTING_HEALTH

	# set initial deck set and draw the initial cards
	# TODO: create the deck size function in the opponent deck
	get_parent().get_node("opponent_field/opponent_deck").deck_size = 8
	get_parent().get_node("opponent_field/opponent_deck/RichTextLabel").text = "8"

	player_deck.draw_initial_hand() # TODO: create the function in the pvp player deck script

	pass
