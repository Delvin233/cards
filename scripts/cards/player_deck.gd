extends Node2D

@onready var card_manager: Node2D = $"../card_manager"
@onready var player_hand: Node2D = $"../player_hand"
@onready var collision_shape: CollisionShape2D = $Area2D/CollisionShape2D
@onready var sprite: Sprite2D = $Sprite2D
@onready var rich_text_label: RichTextLabel = $RichTextLabel

const DRAW_SPEED = 0.4

var card_scene = preload("res://scenes/card.tscn")
# this is practically the cards or number of cards we want to instantiate
var player_deck: Array = ["Joker-Red", "Joker-Black", "Ace-Spade", "Ace-Heart",]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	rich_text_label.text = str(player_deck.size())
	pass # Replace with function body.

func draw_card():
	var card_drawn = player_deck[0]
	player_deck.erase(card_drawn)

	if player_deck.size() == 0:
		collision_shape.disabled = true
		sprite.visible = false
		rich_text_label.visible = false

	rich_text_label.text = str(player_deck.size())
	var new_card = card_scene.instantiate()
	card_manager.add_child(new_card)
	# name the card so the debug can be readable instead of some random numbers
	#new_card.name = "card_" + str(i)
	#print(new_card.name)
	player_hand.add_card_to_hand(new_card, DRAW_SPEED)
	pass
