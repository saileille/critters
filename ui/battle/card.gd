class_name BattleCard
extends PanelContainer

@export var _name: RichTextLabel

var _card: Card


func choose(event: InputEvent, trainer: TrainerBattleState, critter: CritterBattleState, trainers: Array[TrainerBattleState], ui: BattleUI) -> void:
	if !(event is InputEventMouseButton):
		return
	var mouse_event: InputEventMouseButton = event
	if mouse_event.button_index == MOUSE_BUTTON_LEFT and mouse_event.is_pressed():
		trainer.card_chosen.emit(_card, critter, trainers, ui)


func initialise(card: Card) -> void:
	_card = card
	_name.text = card._name
