extends Node2D

@onready var card_manager: Node2D = $"../card_manager"

const HAND_COUNT: int = 5
const CARD_WIDTH: int = 200
const HAND_Y_POSITION: int = 890

var card_scene = preload("res://scenes/card.tscn")
var player_hand: Array = []
var center_screen_x: float

# TODO: Do well to remove the debug print statements
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	center_screen_x = get_viewport().size.x / 2

	for i in range(HAND_COUNT):
		var new_card = card_scene.instantiate()
		card_manager.add_child(new_card)
		# name the card so the debug can be readable instead of some random numbers
		new_card.name = "card_" + str(i)
		# print(new_card.name)
		add_card_to_hand(new_card)

	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func add_card_to_hand(card):
	if card not in player_hand:
		player_hand.insert(0, card)
		update_hand_positions()
	else:
		animate_card_position(card, card.position_in_hand)
	pass

func update_hand_positions():
	for i in range(player_hand.size()):
		var new_position = Vector2(calc_card_position(i), HAND_Y_POSITION)
		var card = player_hand[i]
		card.position_in_hand = new_position
		animate_card_position(card, new_position)
	pass

func calc_card_position(index) -> float:
	var total_width = (player_hand.size() - 1) * CARD_WIDTH
	var x_offset = center_screen_x + (index * CARD_WIDTH)

	return x_offset

func animate_card_position(card, new_position):
	var tween = get_tree().create_tween()
	tween.tween_property(card, "position", new_position, 0.1)
	pass

func remove_card_from_hand(card):
	if card in player_hand:
		player_hand.erase(card)
		update_hand_positions()
	pass
