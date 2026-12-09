extends Projectile

class_name Bullet
## The standard projectile: one ray per step. Cheapest option, so most
## attacks should use this. Does not handle wide shots (see SphereProjectile).

var _query: PhysicsRayQueryParameters3D


func _on_setup() -> void:
	# Built once and reused every frame, so no per-frame allocation.
	_query = PhysicsRayQueryParameters3D.new()
	_query.collision_mask = _hit_mask
	_query.collide_with_areas = true


func _cast(from: Vector3, to: Vector3) -> Dictionary:
	_query.from = from
	_query.to = to
	# Cheap reference assignment. _exclude grows during the retry loop.
	_query.exclude = _exclude
	return get_world_3d().direct_space_state.intersect_ray(_query)
