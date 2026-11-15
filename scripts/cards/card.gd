extends Node2D

signal Hovered
signal HoveredOff

var position_in_hand
var slot_where_card_is: Node2D
var attack
var health
var card_type
var magic_label
var defeated: bool = false
# i lowkey wonder what type a script would be?
# Resource? Script? GDScript? oh well
var magic_script

@onready var card: Node2D = $"."
@onready var area_2d: Area2D = $Area2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	area_2d.mouse_entered.connect(_on_mouse_enterd)
	area_2d.mouse_exited.connect(_on_mouse_exited)

	get_parent().connect_card_signals(self)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_mouse_enterd() -> void:
	emit_signal("Hovered", self)
	pass

func _on_mouse_exited() -> void:
	emit_signal("HoveredOff", self)
	pass
