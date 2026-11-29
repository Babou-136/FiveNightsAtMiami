
extends Node2D

@export var radius: float = 100.0
@export var base_animation_radius: float = 32.0

@onready var area: Area2D = $Area2D
@onready var collision_shape: CollisionShape2D = $Area2D/CollisionShape2D
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var sound: AudioStreamPlayer2D = $AudioStreamPlayer2D


func _ready() -> void:

	var circle = CircleShape2D.new()
	circle.radius = radius
	collision_shape.shape = circle
	
	var scale_factor = radius / base_animation_radius
	sprite.scale = Vector2(scale_factor, scale_factor)
	
	sprite.play("explosion")

	sprite.animation_finished.connect(_on_animation_finished)
	sound.play()

func _physics_process(_delta: float) -> void:
	var bodies = area.get_overlapping_bodies()

	for body in bodies:
		if body.has_method("kill"):
			body.kill()


func _on_animation_finished() -> void:
	sprite.hide()
	area.set_deferred("monitoring", false)
	set_physics_process(false)
	if sound.playing:
		await sound.finished
	queue_free()
