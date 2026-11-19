extends Node2D

@onready var card_manager: Node2D = $"../card_manager"
@onready var player_hand: Node2D = $"../player_hand"
@onready var collision_shape: CollisionShape2D = $Area2D/CollisionShape2D
@onready var sprite: Sprite2D = $Sprite2D
@onready var rich_text_label: RichTextLabel = $RichTextLabel
@onready var deck_timer: Timer = $deck_timer

const CARDS_DATABASE = preload("res://scripts/cards/cards_database.gd")
const DRAW_SPEED = 0.4
const STARTING_HAND_SIZE: int = 5

var card_scene = preload("res://scenes/single_player/mode/card.tscn")
# this is practically the cards or number of cards we want to instantiate
# we'd also look at the cards database for the name and fill in the stats
var player_deck: Array = ["joker_red", "joker_black", "spades_A",
	"hearts_A","joker_black", "spades_A", "clubs_A", "clubs_A"]
var drawn_card_this_turn: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# rich_text_label.text = str(player_deck.size())

	# shuffle the deck obviously :)
	player_deck.shuffle()

	# for i in range(STARTING_HAND_SIZE):
	# 	draw_card()
	# 	drawn_card_this_turn = false
	# drawn_card_this_turn = true
	#
	deck_timer.one_shot = true
	deck_timer.wait_time = 1.0
	pass # Replace with function body.

func draw_initial_hand() -> void:
	deck_timer.start()
	await deck_timer.timeout

	# just to give a small wait between each card thats drawn... eye candy lol
	deck_timer.wait_time = 0.1

	# knowing who is calling this function
	# its "1" for the host and some random numbers for the joiner(s)
	# also since this would initially run on the host, his id is 1, and that value
	# is used to make the conditional in the draw_card_here_and_for_client_opponent rpc function
	var player_id = multiplayer.get_unique_id()

	# drawing cards for both player and opponent
	for i in range(STARTING_HAND_SIZE):
		var card_drawn_name = player_deck[0]
		draw_card_here_and_for_client_opponent(player_id, card_drawn_name)
		rpc("draw_card_here_and_for_client_opponent", player_id, card_drawn_name)
		drawn_card_this_turn = false

		deck_timer.start()
		await deck_timer.timeout
	drawn_card_this_turn = true
	pass

# this would run for player and for connected clients
@rpc("any_peer")
func draw_card_here_and_for_client_opponent(player_id, card_drawn_name) -> void:
	# multiplayer is quite interesting...
	# lots of illusion here and there...
	# so whoever calls this function, his id would be used to draw for himself or for an
	# opponent.
	# host's player id is normally = 1, connected peers, is some random numbers
	if multiplayer.get_unique_id() == player_id:
		draw_card(card_drawn_name)
	else:
		# if the opponent calls this function
		# kinda jank code eeer...
		# ideally create an autoload/singleton/global for the opponent scene would help a lot
		# Below, we get parent of the player field, then the pvp node, then the  opponent node(s)
		get_parent().get_parent().get_node("opponent_field/opponent_deck").draw_card(card_drawn_name)
	pass

func deck_clicked() -> void:
	# NOTE: remove the comments after testing if drawing works
	if drawn_card_this_turn:
		return

	var player_id = multiplayer.get_unique_id()

	var card_drawn_name = player_deck[0]
	draw_card_here_and_for_client_opponent(player_id, card_drawn_name)
	rpc("draw_card_here_and_for_client_opponent", player_id, card_drawn_name)

	pass

func draw_card(card_drawn_name):

	drawn_card_this_turn = true

	player_deck.erase(card_drawn_name)

	if player_deck.size() == 0:
		collision_shape.disabled = true
		# sprite.visible = false
		# rich_text_label.visible = false
		visible = false

	rich_text_label.text = str(player_deck.size())

	var new_card: Node2D = card_scene.instantiate()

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

	pass

	card_manager.add_child(new_card)
	# name the card so the debug can be readable instead of some random numbers
	#new_card.name = "card_" + str(i)
	#print(new_card.name)
	player_hand.add_card_to_hand(new_card, DRAW_SPEED)
	new_card.get_node("AnimationPlayer").play("card_flip")
	pass

func reset_draw() -> void:
	drawn_card_this_turn = false
	pass
