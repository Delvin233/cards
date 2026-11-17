extends Node
# NOTE: soooo... i think a spell is magic lol so id call them magic_spells
# naaaa kinda janky name lol

const ABILITY_TRIGGERED_EVENT:String = "after_attack"

var cards_to_destroy:Array = []
var already_activated: bool = false

func trigger_magic_or_ability(battle_manager_reference: Node,
					card_with_magic: Node2D,
					_input_manager_refernce: Node2D,
					trigger_event: String) -> void:

	# print("can attack twice")

	# a check to make sure the ability can work at all, based on its calls in the
	# card manager and battle manager
	if ABILITY_TRIGGERED_EVENT != trigger_event:
		return

	if already_activated:
		return

	if card_with_magic in battle_manager_reference.player_cards_that_attacked_this_turn:
		battle_manager_reference.player_cards_that_attacked_this_turn.erase(card_with_magic)
		already_activated = true

	pass

func end_turn_reset() -> void:
	# print("end_turn reset for attack_twice ability")
	#
	# with this, we reset the ability
	already_activated = false
	pass
