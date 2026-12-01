class_name BattleCard
extends PanelContainer

@export var _name: RichTextLabel
@export var _effects: RichTextLabel

var _card: Card


## Get the given modifier as a string.
static func _get_modifier_string(n: float) -> String:
	return "x{0}".format([Language.format_number(n)])


func initialise(card: Card) -> void:
	_card = card
	_name.text = card.name
	_effects.text = _get_effects()


## Choose this card.
func choose(event: InputEvent, trainer: TrainerBattleState, critter: CritterBattleState, trainers: Array[TrainerBattleState], ui: BattleUI) -> void:
	if not (event is InputEventMouseButton):
		return
	var mouse_event: InputEventMouseButton = event
	if mouse_event.button_index == MOUSE_BUTTON_LEFT and mouse_event.is_pressed():
		trainer.card_chosen.emit(_card, critter, trainers, ui)


## Get the effects of the card as a string.
func _get_effects() -> String:
	var effects: PackedStringArray = []
	if _card.attack_modifier != 0.0:
		var _b: bool = effects.append("Attack Modifier {0}".format([
			_get_modifier_string(_card.attack_modifier)
		]))
	
	return "\n".join(effects)
