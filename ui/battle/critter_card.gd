class_name BattleCritterCard
extends PanelContainer

@export var _critter_name: RichTextLabel

var _critter: CritterBattleState


func choose(event: InputEvent, trainer: TrainerBattleState, critter: CritterBattleState, card: Card, ui: BattleUI) -> void:
	if !(event is InputEventMouseButton):
		return
	var mouse_event: InputEventMouseButton = event
	if mouse_event.button_index == MOUSE_BUTTON_LEFT and mouse_event.is_pressed():
		trainer.target_chosen.emit(_critter, critter, card, ui)


func initialise(c: CritterBattleState) -> void:
	_critter = c
	_critter_name.text = _critter.critter.data.name
