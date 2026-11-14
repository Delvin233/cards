extends Node2D

@onready var card_manager: Node2D = $"../card_manager"

const CARD_WIDTH: int = 100
const HAND_Y_POSITION: int = 890
const DEFAULT_CARD_MOVEMENT_SPEED: float = 0.2

var player_hand: Array = []
var center_screen_x: float

# TODO: Do well to remove the debug print statements
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	center_screen_x = get_viewport().size.x / 2
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func add_card_to_hand(card, speed: float):
	if card not in player_hand:
		player_hand.insert(0, card)
		update_hand_positions(speed)
	else:
		animate_card_position(card, card.position_in_hand, DEFAULT_CARD_MOVEMENT_SPEED)
	pass

func update_hand_positions(speed: float):
	for i in range(player_hand.size()):
		var new_position = Vector2(calc_card_position(i), HAND_Y_POSITION)
		var card = player_hand[i]
		card.position_in_hand = new_position
		animate_card_position(card, new_position, speed)
	pass

func calc_card_position(index) -> float:
	var x_offset:float = (player_hand.size() - 1) * CARD_WIDTH
	var total_width = center_screen_x + (index * CARD_WIDTH) - x_offset/2

	return total_width

func animate_card_position(card, new_position, speed: float):
	var tween = get_tree().create_tween()
	tween.tween_property(card, "position", new_position, speed)
	pass

func remove_card_from_hand(card):
	if card in player_hand:
		player_hand.erase(card)
		update_hand_positions(DEFAULT_CARD_MOVEMENT_SPEED)
	pass
