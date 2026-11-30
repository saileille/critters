class_name Card
extends Resource

@export var _name: String

## How this card modifies the damage attacking critter deals.
@export var _attack_modifier: float = 0.0

## See if the card accepts a hostile critter as a target.
var targets_hostile_critter: bool = true

## Check if the card needs a target.
var has_target: bool:
	get:
		return targets_hostile_critter


## Apply the card's effect.
func apply_effect(critter: CritterBattleState, target: CritterBattleState) -> void:
	_apply_attack_effect(critter, target)
	critter.turn_cooldown += 1


## Apply the card's attack effect.
func _apply_attack_effect(critter: CritterBattleState, target: CritterBattleState) -> void:
	@warning_ignore("integer_division", "narrowing_conversion")
	var damage: float = critter.critter.data._get_attack_power(self)

	damage = float(damage) * (100.0 / (100.0 + float(target.critter.data.defence)))

	target.critter.hp -= damage
	print("{0} attacks {1} with {2} damage. {1} has {3} HP left...".format([
		critter.critter.data.name, target.critter.data.name, damage, target.critter.hp
	]))

## Get all cards there are.
static func get_all() -> Array[Card]:
	var cards: Array[Card]
	for card: Card in ResourceCrawler.get_all("Card"):
		cards.append(card)
	return cards
