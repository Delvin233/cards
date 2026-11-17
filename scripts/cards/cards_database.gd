# extends Resource
# class_name Cards_Data

const CARDS = {
	# name = [attack, health, card_type, magic/ability_description, magic/ability_script_path]
	"joker_red" = 	[
						3, 6,
						"legend",
						"ability to attack twice",
						"res://scripts/cards/legend_abilities/attack_twice.gd"
					],

	"joker_black" = [
						2, 4,
						"legend",
						"deal 3 damge dircctly to the opponent's health",
						"res://scripts/cards/legend_abilities/spiral_arrow.gd",
					],
	"spades_A" = [
						4, 8,
						"legend",
						null,
						null
				],
	"hearts_A" = [
						5, 10,
						"legend",
						null,
						null
				],

	"clubs_A" = [
						null, null,
						"magic",
						"Deal 6 damge to all opponent cards on the battlefield",
						"res://scripts/cards/magic_cards/clubs_A_spell.gd"
				],
	# "clubs_A" = [5, 10],
	}

# imagine we start adding ritual cards, sacrificing, combo potential cards... oh my days
# hopefully we dont make it as bad as yu gi oh master duels lol...
# we gotta balance that shih mannn

# TODO: try to use a Resource later
# @export var card_name: String = ""
# @export var attack: int = 0
# @export var health: int = 0
# @export var texture: Texture2D
