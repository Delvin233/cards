extends Node2D

signal LeftMouseClicked
signal LeftMouseReleased

@onready var card_manager: Node2D = $"../card_manager"
@onready var battle_manager: Node = $"../battle_manager"
@onready var player_deck: Node2D = $"../player_deck"

const CARD_COLLISION_MASK: int = 1 # player
const CARD_COLLISION_MASK_DECK: int = 4 # its 4 because in when you print the mask at 3
# like its said in the inspector, you'd get an output of 4
const CARD_COLLISION_MASK_OPPONENT: int = 8 # 8 because the value at mask 4 in the inspector
# prints 8

# we set it to true now, since both host and joiner are instantiated as "player"
# on their devices
# we also set the disable and visible property to off/unticked in the inspector
# for the end turn button, since like i said on top, both are "player"
var inputs_disabled: bool = true

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index ==  MOUSE_BUTTON_LEFT:
		if event.is_pressed():
			emit_signal("LeftMouseClicked")
			raycast_at_cursor()
		else:
			emit_signal("LeftMouseReleased")

func raycast_at_cursor() -> void:
	if inputs_disabled:
		return # we dont want to run the code below when we disable inputs...
				# though Godot has a function to do that, i guess we can
				# do it how we want manually

	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas= true

	var result = space_state.intersect_point(parameters)
	if result.size() > 0:
		var result_collision_mask = result[0].collider.collision_mask
		if result_collision_mask == CARD_COLLISION_MASK:
			# card click
			var card_found: Node2D = result[0].collider.get_parent()
			if card_found:
				card_manager.card_clicked(card_found)
		elif result_collision_mask == CARD_COLLISION_MASK_DECK:
				# player_deck clicked
				player_deck.deck_clicked()
		elif result_collision_mask == CARD_COLLISION_MASK_OPPONENT:
			# card click
			battle_manager.opponent_card_selected(result[0].collider.get_parent())
		pass
	pass
