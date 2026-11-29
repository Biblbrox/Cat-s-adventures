extends Node2D

@export var green_amount = 14
@export var orange_amount = 20

@onready var green_leafes: GPUParticles2D = $LeavesGreen
@onready var orange_leafes: GPUParticles2D = $LeavesOrange


func _ready() -> void:
	green_leafes.amount = green_amount
	orange_leafes.amount = orange_amount

