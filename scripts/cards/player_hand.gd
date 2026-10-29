extends Node2D

@onready var card_manager: Node2D = $"../card_manager"

const HAND_COUNT: int = 2
var card_scene = preload("res://scenes/card.tscn")
var player_cards: Array = []


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in range(HAND_COUNT):
		var new_card = card_scene.instantiate()
		card_manager.add_child(new_card)
		# name the card so the debug can be readable instead of some random numbers
		new_card.name = "card"
		add_card_to_hand(new_card)

	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func add_card_to_hand(card):

	pass
