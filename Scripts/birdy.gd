extends CharacterBody2D
class_name Birdy

signal died
signal shot_requested(origin: Vector2)

enum State { IDLE, FLYING, DEAD }

const GRAVITY: float = 1000.0
const MAX_FALL_SPEED: float = 600.0
const FLAP_SPEED: float = -500.0
const START_POS := Vector2(180, 324)
const KILL_MARGIN: float = 40.0
const TILT_MIN_DEG: float = -25.0
const TILT_MAX_DEG: float = 70.0

var state: State = State.IDLE

@onready var muzzle: Marker2D = $Muzzle
@onready var visual: Polygon2D = $Visual

func _ready() -> void:
	reset()

func reset() -> void:
	state = State.IDLE
	velocity = Vector2.ZERO
	position = START_POS
	rotation = 0.0
	visual.modulate = Color.WHITE

func _physics_process(delta: float) -> void:
	if state == State.IDLE:
		return
	
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL_SPEED)
	
	match state:
		State.FLYING:
			rotation = deg_to_rad(clampf(velocity.y * 0.08, TILT_MIN_DEG, TILT_MAX_DEG))
			var collision := move_and_collide(velocity * delta)
			if collision:
				die()
			elif _is_out_of_bounds():
				die()
		State.DEAD:
			rotation = PI / 2
			position += velocity * delta

func flap() -> void:
	if state == State.DEAD:
		return
	state = State.FLYING
	velocity.y = FLAP_SPEED
	shot_requested.emit(muzzle.global_position)

func die() -> void:
	if state == State.DEAD:
		return
	state = State.DEAD
	visual.modulate = Color(1.0, 0.35, 0.35)
	died.emit()

func _is_out_of_bounds() -> bool:
	var h := get_viewport_rect().size.y
	return position.y > h + KILL_MARGIN or position.y < -KILL_MARGIN
