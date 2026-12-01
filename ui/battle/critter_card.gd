class_name BattleCritterCard
extends PanelContainer
## A [CritterBattleState]'s UI representation in battle.

## UI element for displaying the critter's name.
@export var _critter_name: RichTextLabel

## UI element for displaying the critter's HP.
@export var _critter_hp: RichTextLabel

## The critter this UI element represents.
var battle_state: CritterBattleState


## Initialise the object.
func initialise(c: CritterBattleState) -> void:
	battle_state = c
	_critter_name.text = battle_state.critter.data.name
	_update()


## Choosing this critter as target.
func choose(
		event: InputEvent, trainer: TrainerBattleState,
		targeter: CritterBattleState, card: Card, ui: BattleUI
) -> void:
	if not (event is InputEventMouseButton):
		return
	
	var mouse_event: InputEventMouseButton = event
	if (
			mouse_event.button_index == MOUSE_BUTTON_LEFT
			and mouse_event.is_pressed()
	):
		trainer.target_chosen.emit(battle_state, targeter, card, ui)


## Update the info displayed on the UI element.
func _update() -> void:
	_update_hp()


## Update the HP.
func _update_hp() -> void:
	_critter_hp.text = "{0} / {1}".format([
		Language.format_number(battle_state.critter.hp),
		Language.format_number(battle_state.critter.data.max_hp)
	])
