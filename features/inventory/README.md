# Inventory

`features/inventory/inventory.gd` (class `Inventory`), available as **`Game.inventory`**.

Port of the web version's `src/UI/Inventory/Inventory.ts`: a store of items by name and
quantity. Like the web version, the game does not hand out items yet; the inventory is
there for weapons, potions or keys to come.

| Method | Web | Does |
|---|---|---|
| `add(name, quantity)` | `set` | adds `quantity` of an item; a quantity of 0 or less removes it |
| `get_count(name)` | `get` | how many there are (0 if none) |
| `has(name)` | `has` | whether there are any |
| `remove(name)` | `remove` | removes the item entirely |
| `get_all_items()` | `getAllItems` | a copy of every item and its quantity |
| `get_item_count()` | `getItemCount` | how many different items |
| `get_total_quantity()` | `getTotalQuantity` | the sum of all quantities |
| `clear()` | — | empties the inventory |
| `get_cash()` / `set_cash()`, `get_health()` / `set_health()` | `getCash` … `setHealth` | forward to `Game.cash` / `Game.health`, so the HUD updates |

`changed(item_name, quantity)` is emitted on every change (quantity 0 when removed).

The pause menu's save file includes the items (`"items": {...}`), which the web version
does not save.
