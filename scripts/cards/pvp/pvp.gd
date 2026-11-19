extends Node2D

@export var player_field_scene: PackedScene
@export var opponent_field_scene: PackedScene

@onready var host_button: Button = $host_button
@onready var join_button: Button = $join_button

const PORT: int = 6767
# incase you want to play with other, you place your computer's ip address here
# as usual to connect, errr.... oh damn, this isnt a website... i'd have to research
# TODO: research how to connect with a different pc
const SERVER_ADDRESS: String = "localhost"

# create a multiplayer object using the ENet networking library
var peer = ENetMultiplayerPeer.new()

func _ready() -> void:
	host_button.pressed.connect(on_host_button_pressed)
	join_button.pressed.connect(on_join_button_pressed)

	pass

func disable_buttons() -> void:
	host_button.disabled = true
	host_button.visible = false

	join_button.disabled = true
	join_button.visible = false
	pass

func on_host_button_pressed() -> void:
	disable_buttons()

	# set our multiplayer object called peer to a server that listens on a port
	peer.create_server(PORT)

	# multiplaye is a built in property of all scenes in Godot
	# multiplayer_peer is a property of multiplayer where can assign the object responsible for
	# networking
	multiplayer.multiplayer_peer = peer

	multiplayer.peer_connected.connect(on_peer_connected)

	# instantiate the player field
	var player_scene = player_field_scene.instantiate()
	add_child(player_scene)

	# NOTE: we could have connected the opponent field here, but we only want it to show
	# when the opponent really connects...
	# hence we'd use the on_peer_connected function which we called some lines above
	pass

func on_join_button_pressed() -> void:
	disable_buttons()

	# create a client
	peer.create_client(SERVER_ADDRESS, PORT)

	# multiplaye is a built in property of all scenes in Godot
	# multiplayer_peer is a property of multiplayer where can assign the object responsible for
	# networking
	multiplayer.multiplayer_peer = peer

	# instantiate the player field
	var player_scene = player_field_scene.instantiate()
	add_child(player_scene)

	# instantiate the opponent field
	var opponent_scene = opponent_field_scene.instantiate()
	add_child(opponent_scene)

	player_scene.client_setup()
	pass

# this actually kinda belongs to the host lol
func on_peer_connected(peer_id) -> void:
	print("player_joined")

	# instantiate the opponent field
	# its actually funny that its kinda like a visual trick but its not lol...
	# the player would see you as an opponent, yet the other player sees you, who sees him
	# as an opponent, as an opponent lol
	var opponent_scene = opponent_field_scene.instantiate()
	add_child(opponent_scene)

	get_node("player_field").host_setup()
	pass
