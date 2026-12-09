extends Node2D
var boids: Array[Boid] = []

@export var boid_scale = 0.04
@export var speed = 200
@export var number_of_boids = 25

@export var speed_lim = 100
var screen: Vector2
var boid_prime: Boid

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
	move_all_boids(delta)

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
func jail_the_boid(boid:Boid) -> void:
	boid.position.x = wrapf(boid.position.x, 0.0, screen.x)
	boid.position.y = wrapf(boid.position.y, 0.0, screen.y)
