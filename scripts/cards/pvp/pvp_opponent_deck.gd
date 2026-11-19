extends Node2D

@onready var card_manager: Node2D = $"../card_manager"
@onready var opponent_hand: Node2D = $"../opponent_hand"
@onready var sprite: Sprite2D = $Sprite2D
@onready var rich_text_label: RichTextLabel = $RichTextLabel

const CARDS_DATABASE = preload("res://scripts/cards/cards_database.gd")
const DRAW_SPEED = 0.4
const STARTING_HAND_SIZE: int = 5

var card_scene = preload("res://scenes/single_player/mode/opponent_card.tscn")
# this is practically the cards or number of cards we want to instantiate
# we'd also look at the cards database for the name and fill in the stats
# var opponent_deck: Array = ["joker_red", "joker_black", "spades_A",
# 	"hearts_A","joker_black", "spades_A", "clubs_A", "clubs_A"]
var deck_size: int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:

	# shuffle the deck obviously :)
	# opponent_deck.shuffle()

	# for i in range(STARTING_HAND_SIZE):
	# 	draw_card()
	pass

func draw_card(card_drawn_name: String):
	# var card_drawn_name = opponent_deck[0]
	# opponent_deck.erase(card_drawn_name)

	# if opponent_deck.size() == 0:
	# 	sprite.visible = false
	# 	rich_text_label.visible = false

	# rich_text_label.text = str(opponent_deck.size())
	if deck_size - 1 == 0:
		visible  = false
	else:
		deck_size -= 1
		rich_text_label.text = str(deck_size)


	var new_card = card_scene.instantiate()

	# id create an array of paths and loop through it
	# and check if the file exists
	# i could do what i have below or i strip the first name: card_drawn_name.split("_")[0],
	# of the card_drawn_name since
	# it has the name of the folder, include it in the path and just do the filecheck
	# on a single line of res://... lol
	var possible_paths = [
		"res://assets/cardz/joker/" + card_drawn_name + ".png",
		"res://assets/cardz/spades/" + card_drawn_name + ".png",
		"res://assets/cardz/hearts/" + card_drawn_name + ".png",
		"res://assets/cardz/clubs/" + card_drawn_name + ".png",
		"res://assets/cardz/diamonds/" + card_drawn_name + ".png",
		]
	var final_path = ""
	for path in possible_paths:
		if FileAccess.file_exists(path):
			final_path = path
			break

	if final_path != "":
		new_card.get_node("card_image").texture = load(final_path)
	else:
		print("file doesnt exist")

	new_card.card_type = CARDS_DATABASE.CARDS[card_drawn_name][2]
	# id use ability so that i can use the same rich text label to handle both legend
	# and magic abilities

	if new_card.card_type == "legend":
		new_card.attack =  CARDS_DATABASE.CARDS[card_drawn_name][0]
		new_card.health =  CARDS_DATABASE.CARDS[card_drawn_name][1]

		new_card.get_node("attack").text = str(new_card.attack)
		new_card.get_node("health").text = str(new_card.health)

	else:
		new_card.get_node("attack").visible = false
		new_card.get_node("health").visible = false

	# setting up for all forms and kinds of abilities, whether magic or a legend ability
	var magic_ability_script_path = CARDS_DATABASE.CARDS[card_drawn_name][4]
	new_card.magic_ability_label = CARDS_DATABASE.CARDS[card_drawn_name][3]
	if magic_ability_script_path:
		new_card.magic_ability_script = load(magic_ability_script_path).new()
		new_card.get_node("ability").text = new_card.magic_ability_label
	else:
		new_card.get_node("ability").visible = false

	card_manager.add_child(new_card)
	# name the card so the debug can be readable instead of some random numbers
	#new_card.name = "card_" + str(i)
	#print(new_card.name)
	opponent_hand.add_card_to_hand(new_card, DRAW_SPEED)

	# DEBUG: might enable and disable to check for debugs
	# new_card.get_node("AnimationPlayer").play("card_flip")
	pass
