extends Node

class_name UpgradeComponent
## Runs every upgrade node on this body, in priority order, at fire time
## and at impact. Also tells nodes when to apply and remove their stat
## changes. Holds no stacks and makes no decisions about the hit or the stats.

var _nodes: Array[Upgrade] = []
var _stats: EntityStats


## Called by the parent after the stats are built.
func initialize(new_stats: EntityStats) -> void:
	_stats = new_stats
	for node: Upgrade in _nodes:
		node.apply_stats(_stats)


## Called by whatever grants an upgrade (pickup, shop, base bonus).
func add_upgrade(node: Upgrade) -> void:
	if _nodes.has(node):
		return
	_nodes.append(node)
	_nodes.sort_custom(_compare_priority)
	if _stats != null:
		node.apply_stats(_stats)


func remove_upgrade(node: Upgrade) -> void:
	if not _nodes.has(node):
		return
	_nodes.erase(node)
	if _stats != null:
		node.remove_stats(_stats)


## Step 3: fire time. The target is unknown, so only target-independent changes.
func modify_hit(hit: HitInfo) -> HitInfo:
	for node: Upgrade in _nodes:
		node.modify_hit(hit)
	return hit


## Step 5: impact. The target is known, so nodes can react to it.
func land_hit(hit: HitInfo, target: Node3D) -> HitInfo:
	for node: Upgrade in _nodes:
		node.land_hit(hit, target)
	return hit


func _compare_priority(a: Upgrade, b: Upgrade) -> bool:
	return a.priority < b.priority
