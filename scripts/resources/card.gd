class_name Card
extends Resource
## A card used during a battle.

## The name of the card.
@export var name: String

@export_group("Effects Against Opponent")

## How this card modifies the damage attacking critter deals. Leave to 0.0 if
## the card deals no damage.
@export_range(0.0, 2.0, 0.01, "or_greater") var attack_modifier: float = 0.0

## How many turns this card makes the target skip. Leave to 0 if the card does
## not make the target skip any turns.
@export_range(0, 5, 1, "or_greater") var skip_turns: int = 0

@export_group("Effects Towards Friendlies")

## How big share of the critter's max HP this card gives to the target.
@export_range(0.0, 1.0, 0.01) var heal_hp_share: float = 0

## See if the card accepts a hostile critter as a target.
var targets_hostile_critter: bool:
	get:
		return attack_modifier > 0.0 or skip_turns > 0

## See if the card accepts a friendly critter as a target.
var targets_friendly_critter: bool:
	get:
		return heal_hp_share > 0.0

## Check if the card needs a target.
var has_target: bool:
	get:
		return targets_hostile_critter or targets_friendly_critter


## Get all cards in the game.
static func get_all() -> Array[Card]:
	var cards: Array[Card] = []
	for card: Card in ResourceCrawler.get_all("Card"):
		cards.append(card)
	return cards


## Apply the card's effect.
func apply_effect(critter: CritterBattleState, target: CritterBattleState) -> void:
	_apply_attack_effect(critter, target)
	_apply_skip_turn_effect(critter, target)
	_apply_heal_hp_effect(critter, target)
	critter.turn_cooldown += 1


## Apply the card's attack effect.
func _apply_attack_effect(critter: CritterBattleState, target: CritterBattleState) -> void:
	var damage: float = critter.critter.data.get_attack_power(self)
	damage = damage * (100.0 / (100.0 + float(target.critter.data.defence)))
	target.critter.hp -= int(damage)

	if damage != 0.0:
		print("{0} attacks {1} with {2} damage. {1} has {3} HP left...".format([
			critter.critter.data.name, target.critter.data.name, damage,
			target.critter.hp
		]))


func _apply_skip_turn_effect(critter: CritterBattleState, target: CritterBattleState) -> void:
	target.turn_cooldown += skip_turns
	if skip_turns != 0:
		print("{0} makes {1} skip {2} turns...".format([
			critter.critter.data.name, target.critter.data.name, skip_turns
		]))


func _apply_heal_hp_effect(critter: CritterBattleState, target: CritterBattleState) -> void:
	var heal_hp: int = int(critter.critter.data.max_hp * heal_hp_share)
	target.critter.hp += heal_hp
	if heal_hp_share != 0.0:
		print("{0} heals {1} with {2} HP. {1} now has {3} HP...".format([
			critter.critter.data.name, target.critter.data.name, heal_hp,
			target.critter.hp
		]))
