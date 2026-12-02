extends Node2D

enum State { READY, RUNNING, GAME_OVER }

const RETRY_LOCKOUT: float = 0.4

const PROJECTILE_SCENE: PackedScene = preload("res://Scenes/projectile.tscn")

var state: State = State.READY
var _retry_locked: bool = false

@onready var birdy: Birdy = $Birdy

@onready var projectiles: Node2D = $Projectiles

func _ready() -> void:
	birdy.died.connect(_on_birdy_died)
	birdy.shot_requested.connect(_on_shot_requested)
	_enter_ready()


func _unhandled_input(event: InputEvent) -> void:
	if event .is_action_pressed("flap"):
		_on_flap_pressed()
	elif event .is_action_released("restart"):
		_enter_ready()


func _on_flap_pressed() -> void:
	match state:
		State.READY:
			_start_run()
			birdy.flap()
		State.RUNNING:
			birdy.flap()
		State.GAME_OVER:
			if _retry_locked:
				return
			_enter_ready()
			_start_run()
			birdy.flap()


func _set_state(new_state: State) -> void:
	state = new_state
	print ("Game state ->" , State.keys()[state])

func _enter_ready() -> void:
	_set_state(State.READY)
	_clear_container(projectiles)
	birdy.reset()

func _start_run() -> void:
	_set_state(State.RUNNING)

func _on_birdy_died() -> void:
	_set_state(State.GAME_OVER)
	_retry_locked = true
	get_tree().create_timer(RETRY_LOCKOUT).timeout.connect(func(): _retry_locked = false)

func _on_shot_requested(origin: Vector2) -> void:
	if state != State.RUNNING:
		return
	var bolt := PROJECTILE_SCENE.instantiate()
	projectiles.add_child(bolt)
	bolt.global_position = origin

func _clear_container(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()
