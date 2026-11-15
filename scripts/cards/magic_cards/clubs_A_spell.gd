extends Node
# NOTE: soooo... i think a spell is magic lol so id call them magic_spells
# naaaa kinda janky name lol

const DAMAGE_TO_ALL_CARDS_ON_OPPONENT_BATTLE_FIELD: int = 6

var cards_to_destroy:Array = []

func trigger_magic(battle_manager_reference: Node,
					card_with_magic: Node2D,
					input_manager_refernce: Node2D) -> void:

	print("magic_card_played")

	# disable inputs when we trigger the magic
	input_manager_refernce.inputs_disabled = true

	# disable the end turn button whiles the ability is going on
	battle_manager_reference.enable_end_turn_button(false)

	await battle_manager_reference.wait_a_bit(1.0)

	# dealing damage
	for card in battle_manager_reference.opponent_cards_on_battle_field:
		card.health = max(0, card.health - DAMAGE_TO_ALL_CARDS_ON_OPPONENT_BATTLE_FIELD)
		card.get_node("health").text = str(card.health)

		if card.health < 1:
			cards_to_destroy.append(card)

	await battle_manager_reference.wait_a_bit(1.0)

	if cards_to_destroy.size() > 0:
		for card in cards_to_destroy:
			battle_manager_reference.destroy_card(card, "opponent")

	battle_manager_reference.destroy_card(card_with_magic, "player")
	await battle_manager_reference.wait_a_bit(1.0)

	# enable the end turn button whiles the ability is going finished
	battle_manager_reference.enable_end_turn_button(true)

	# enable inputs after we trigger the magic
	input_manager_refernce.inputs_disabled = false
	pass
