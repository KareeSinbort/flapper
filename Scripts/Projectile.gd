extends CharacterBody2D
class_name Projectile

const SPEED: float = 800.0
const DESPAWN_MARGIN: float = 64.0


func _physics_process(delta: float) -> void:
	var collision := move_and_collide(Vector2(SPEED * delta, 0.0))
	if collision:
		_resolve_hit(collision.get_collider())
		return

	if global_position.x > get_viewport_rect().size.x + DESPAWN_MARGIN:
		queue_free()


func _resolve_hit(collider: Object) -> void:
	if collider != null and collider.has_method("take_hit"):
		collider.take_hit(1)
	queue_free()
