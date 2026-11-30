extends CharacterBody2D

const Gravity : int = 1000
const Max_Vel : int = 600
const Flap_Speed : int = -500
var flying : bool = false
var falling : bool = false
const Start_Pos = Vector2(100, 400)


func ready():
	reset()
func reset():
	falling = false
	flying = false
	position = Start_Pos
	set_rotation(0)
	
func _physics_process(delta):
	if flying or falling:
		velocity.y += Gravity * delta
		if velocity.y > Max_Vel:
			velocity.y = Max_Vel
		if flying:
			set_rotation(deg_to_rad(velocity.y * 0.05))
		elif falling:
			set_rotation(PI/2)
		move_and_collide(velocity * delta)
		
func flap():
	velocity.y = Flap_Speed
