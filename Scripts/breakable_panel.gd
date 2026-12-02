extends AnimatableBody2D
class_name BreakablePanel

signal broken(panel: BreakablePanel)

const COLOR_NORMAL := Color("4fc3a1")
const COLOR_ARMORED := Color("8e9aa6")
const COLOR_DAMAGED := Color("f2e55c")

@export var max_hp: int = 1
@export var panel_size: Vector2 = Vector2(28.0, 90.0)

var hp: int = 1

@onready var visual: Polygon2D = $Visual
@onready var shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	shape.shape = shape.shape.duplicate()
	configure(max_hp, panel_size)

func configure(new_max_hp: int, new_size: Vector2) -> void:
	max_hp = maxi(1, new_max_hp)
	panel_size = new_size
	hp = max_hp
	_apply_size()
	_apply_color()
	visual.visible = true
	shape.set_deferred("disabled", false)


func take_hit(amount: int = 1) -> void:
	if hp <= 0:
		return
	hp -= amount
	if hp > 0:
		_apply_color()
		return
	_break()


func is_broken() -> bool:
	return hp <= 0

func _break() -> void:
	hp = 0
	visual.visible = false
	shape.set_deferred("disabled", true)
	broken.emit(self)


func _apply_size() -> void:
	var half := panel_size * 0.5
	visual.polygon = PackedVector2Array([
		Vector2(-half.x, -half.y),
		Vector2(half.x, -half.y),
		Vector2(half.x, half.y),
		Vector2(-half.x, half.y),
	])
	var rect := shape.shape as RectangleShape2D
	rect.size = panel_size

func _apply_color() -> void:
	if hp >= 2:
		visual.color = COLOR_ARMORED
	elif max_hp > 1:
		visual.color = COLOR_DAMAGED
	else:
		visual.color = COLOR_DAMAGED
