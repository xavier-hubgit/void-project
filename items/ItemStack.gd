extends RefCounted

class_name ItemStack
## Runtime state for one stack of an item. Holds a reference to its
## ItemData (never written to) plus the stack count.
## Does not decide what the item does.

var item_data: ItemData
var count: int = 1


func _init(data: ItemData, new_count: int = 1) -> void:
	item_data = data
	count = new_count
