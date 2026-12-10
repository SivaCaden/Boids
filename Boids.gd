extends Node2D
var boids: Array[Boid] = []

@export var boid_scale = 0.04
@export var speed = 200
@export var number_of_boids = 25

@export var speed_lim = 100
var screen: Vector2
var boid_prime: Boid

#=============== new testing vars ===============

var new_velocities := []

@export var view_radius := 75

@export var seperation_radius := 25
@export var cohesion_weight := 1.0
@export var alignment_weight := 1.0

@export var seperation_weight := 1500.0 # large becuase 1/(dist^{2}) falloff

@export var max_acceleration := 300
@export var min_speed := 100.0
@export var max_speed := 200.0
# ========= end of new testing vars ============




# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen = get_viewport_rect().size
	print("Constructing Boid Prime")
	var boird = Boid.new()
	print("Boid Prime is constructed and ready...")
	print("loading the boidz")
	for num in range(0, number_of_boids):
		var boid:Boid = boird.duplicate()
		boid.name = "boid " + str(num)
		boid.position = Vector2(randf() * screen.x, randf() * screen.y)
		boid.velocity = Vector2.from_angle(randf() * TAU ) * speed
		boids.append(boid)
		add_child(boid)
	boird.free()
	boid_prime = boids[0]
	print("loaded the boids")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	move_all_boids_again(delta)

func move_all_boids_again(delta: float) -> void:
	new_velocities.clear()
	var center: Vector2
	var average_velocity: Vector2
	var push: Vector2
	var n: int

	for boid:Boid in boids:

		center = Vector2.ZERO
		average_velocity = Vector2.ZERO
		push = Vector2.ZERO
		n = 0

		for other in boids:
			if boid == other:
				continue

			var offset := wrapped_offset(other, boid)
			var offset_len := offset.length()
			
			# limit the max view radius to avoid boids that are too far away
			if (offset_len > view_radius):
				continue

			center += other.position
			average_velocity += other.velocity
			n += 1

			if (offset_len < seperation_radius and offset_len > 0):
				push -= offset / (offset_len * offset_len)

		var acceleration: Vector2 = Vector2.ZERO
		if (n > 0):
			center /= n
			average_velocity /= n 
			acceleration += cohesion_weight * (center - boid.position)
			acceleration += alignment_weight * (average_velocity - boid.velocity)
			acceleration += seperation_weight * push
		acceleration = limit_length(acceleration, max_acceleration)

		var v := boid.velocity + acceleration * delta
		v = clamp_length(v, min_speed, max_speed)

		new_velocities.append(v)

	for i in range(boids.size()):
		boids[i].velocity = new_velocities[i]
		jail_the_boid(boids[i])

func limit_length(v:Vector2, max_len:float ) -> Vector2:
	var length = v.length()
	if (length > max_len and length > 0):
		return v / length * max_len
	return v

func clamp_length(v, min_len, max_len) -> Vector2:
	var length = v.length()
	if (length == 0):
		return v
	if (length > max_len):
		return v / length * max_len
	if (length < min_len):
		return v / length * min_len
	return v

func wrapped_offset(source:Boid, dest:Boid) -> Vector2:
	var offset := source.position - dest.position
	if offset.x > screen.x/2: offset.x -= screen.x
	if offset.x < -screen.x/2: offset.x += screen.x
	if offset.y > screen.y/2: offset.y -= screen.y
	if offset.y < -screen.y/2: offset.y += screen.y
	return offset

func jail_the_boid(boid:Boid) -> void:
	boid.position.x = wrapf(boid.position.x, 0.0, screen.x)
	boid.position.y = wrapf(boid.position.y, 0.0, screen.y)

# Legacy

func move_all_boids(delta: float) -> void:

	var v1 := Vector2.ZERO
	var v2 := Vector2.ZERO
	var v3 := Vector2.ZERO
	var v4 := Vector2.ZERO

	for boid:Boid in boids:

		v1 = rule1(boid, boids)
		v2 = rule2(boid, boids)
		v3 = rule3(boid, boids)
		v4 = strong_wind(boid)

		boid.velocity += (v1 + v2 + v3 + v4)
		cap_speed(boid)
		jail_the_boid(boid)
		

		if (boid == boids[0]):
			print("Boid Prime x: ", boid.position.x)
			print("Boid Prime y: ", boid.position.y)

func rule1(boid: Boid, boids: Array[Boid]) -> Vector2:
	var pcjohn = Vector2.ZERO
	for bloid:Boid in boids:
		if boid == bloid:
			continue
		pcjohn += bloid.position
	pcjohn = pcjohn/ (len(boids)-1)
	return (pcjohn - boid.position) / 20

func rule2(boid: Boid, boids: Array[Boid]) -> Vector2:
	var c = Vector2.ZERO
	for bloid:Boid in boids:
		if (bloid == boid):
			continue
		if (abs(bloid.position.distance_to(boid.position)) < 30):
			c = c - (bloid.position - boid.position)
	return c

func rule3(boid: Boid, boids: Array[Boid]) -> Vector2:
	var pvjohn := Vector2.ZERO
	for bloid:Boid in boids:
		if (bloid == boid):
			continue
		pvjohn += bloid.velocity
	pvjohn = pvjohn / (len(boids)-1)
	return (pvjohn - boid.velocity) / 4
	
	
func cap_speed(boid:Boid) -> void:
	
	pass
func strong_wind(boid:Boid) -> Vector2:
	var wind := Vector2.LEFT / 10
	return wind
