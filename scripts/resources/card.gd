class_name Card
extends Resource
## A card used during a battle.

## The name of the card.
@export var name: String

## How this card modifies the damage attacking critter deals.
@export var attack_modifier: float = 0.0

## See if the card accepts a hostile critter as a target.
var targets_hostile_critter: bool = true

## Check if the card needs a target.
var has_target: bool:
	get:
		return targets_hostile_critter


## Get all cards in the game.
static func get_all() -> Array[Card]:
	var cards: Array[Card] = []
	for card: Card in ResourceCrawler.get_all("Card"):
		cards.append(card)
	return cards


## Apply the card's effect.
func apply_effect(critter: CritterBattleState, target: CritterBattleState) -> void:
	_apply_attack_effect(critter, target)
	critter.turn_cooldown += 1


## Apply the card's attack effect.
func _apply_attack_effect(critter: CritterBattleState, target: CritterBattleState) -> void:
	var damage: float = critter.critter.data.get_attack_power(self)
	damage = damage * (100.0 / (100.0 + float(target.critter.data.defence)))
	target.critter.hp -= int(damage)

	print("{0} attacks {1} with {2} damage. {1} has {3} HP left...".format([
		critter.critter.data.name, target.critter.data.name, damage, target.critter.hp
	]))
