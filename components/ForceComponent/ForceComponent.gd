extends Component

class_name ForceComponent
## act as glue between the movement component and body controllers
## to exert more control over individual forces.

## NOTE intended to be spawned in whenever a force is applied

var acting_component: MovementComponent
var force_value: Vector3
var force_name: String
var duration: float
signal force_decayed

func _physics_process(_delta: float) -> void:
	acting_component.move(force_name, force_value)

func force_decay():
	var tween = create_tween()
	tween.tween_property(self, "force_value", Vector3.ZERO, duration)
	tween.finished.connect(_force_decayed)

func _force_decayed():
	acting_component.remove_force(force_name)
	force_decayed.emit()
	queue_free()
