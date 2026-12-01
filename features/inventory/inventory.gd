class_name Inventory
extends RefCounted
## The player's items: a name -> quantity store.
##
## Port of the web version's src/UI/Inventory/Inventory.ts. Cash and health live in
## the Game autoload's score store (see features/core); the accessors here forward to
## it, as Inventory.ts' setCash / setHealth update the same HUD.

signal changed(item_name: String, quantity: int)

var items := {}


## Adds `quantity` of an item (Inventory.ts' set); a quantity of 0 or less removes it.
func add(item_name: String, quantity: int) -> void:
	if quantity <= 0:
		remove(item_name)
		return
	items[item_name] = int(items.get(item_name, 0)) + quantity
	changed.emit(item_name, items[item_name])


## How many of an item there are (0 if none).
func get_count(item_name: String) -> int:
	return int(items.get(item_name, 0))


func has(item_name: String) -> bool:
	return items.has(item_name)


func remove(item_name: String) -> void:
	if items.erase(item_name):
		changed.emit(item_name, 0)


## A copy of every item and its quantity.
func get_all_items() -> Dictionary:
	return items.duplicate()


## How many different items there are.
func get_item_count() -> int:
	return items.size()


## The sum of every item's quantity.
func get_total_quantity() -> int:
	var total := 0
	for quantity in items.values():
		total += int(quantity)
	return total


func clear() -> void:
	items.clear()


# Cash and health, forwarded to the score store.
func get_cash() -> int:
	return Game.cash

func set_cash(amount: int) -> void:
	Game.cash = amount

func get_health() -> int:
	return Game.health

func set_health(amount: int) -> void:
	Game.health = amount
