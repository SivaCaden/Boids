class_name Boid
extends Node2D

@export var velocity := Vector2.ZERO

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	var red_boid = preload("res://boid_sprite_red.png")
	var oragne_boid = preload("res://boid_sprite_orange.png")
	var tan_boid = preload("res://boid_sprite_tan.png")
	var rand := randi() % 3
			
	
	var img = preload("res://boid.png")
	var texture = Sprite2D.new()
	
	match rand:
		0: texture.texture = red_boid
		1: texture.texture = oragne_boid
		2: texture.texture = tan_boid
		_: texture.texture = img
		
	texture.rotation = PI / 2 # fix sprite rotation issue
	scale = Vector2(0.5,0.5)
	add_child(texture)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	position += velocity * delta
	rotation = velocity.angle()
