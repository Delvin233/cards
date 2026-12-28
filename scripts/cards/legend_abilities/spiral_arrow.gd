extends Node
# NOTE: soooo... i think a spell is magic lol so id call them magic_spells
# naaaa kinda janky name lol
#
# this is to directly deal damage to the opponents health
# we could have used the direct attack function in the battle manager,  however it has lots
# of edge cases in it, hence we'd create a simpler function in the battle manager
# that can be reused over and over
#
# remove this shih later: if you know the reference for spiral arrow, then you know ball

const ARROW_DAMAGE: int = 3
const ABILITY_TRIGGERED_EVENT:String = "on_card_placed"

var cards_to_destroy:Array = []

#
# NOTE: all forms of magic or abilities should use the same trigger_magic_or_ability(params)
# function name
func trigger_magic_or_ability(battle_manager_reference: Node,
					_card_with_magic: Node2D,
					input_manager_refernce: Node2D,
					trigger_event: String) -> void:

	# print("spiral_arrow_triggered")

	# a check to make sure the ability can work at all, based on its calls in the
	# card manager and battle manager
	if ABILITY_TRIGGERED_EVENT != trigger_event:
		return

	# disable inputs when we trigger the magic
	input_manager_refernce.inputs_disabled = true

	# disable the end turn button whiles the ability is going on
	battle_manager_reference.enable_end_turn_button(false)

	await battle_manager_reference.wait_a_bit(1.0)

	battle_manager_reference.direct_damage_to_opponent_health(ARROW_DAMAGE)

	await battle_manager_reference.wait_a_bit(1.0)

	# enable the end turn button whiles the ability is going finished
	battle_manager_reference.enable_end_turn_button(true)

	# enable inputs after we trigger the magic
	input_manager_refernce.inputs_disabled = false
	pass

func end_turn_reset() -> void:
	# print("turn ended for spiral arrow ability")
	pass
