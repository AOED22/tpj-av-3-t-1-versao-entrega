extends Node3D

@onready var anim: AnimatedSprite3D = $AnimatedSprite3D



func _ready() -> void:
	anim.play("idle")
	


func tomar_dano():
	anim.play("die")
	await anim.animation_finished 
	queue_free()
