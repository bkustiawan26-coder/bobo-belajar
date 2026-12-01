class_name Door
extends Node3D

var key := ""
var mode := "enter"
var prompt := "Masuk"
var interact_range := 3.2

func _ready() -> void:
	add_to_group("interactable")
	var ring := P.cyl(self, 0.55, 0.04, Vector3(0, -1.15, 0), Color(1.0, 0.85, 0.3, 0.7), false, -1, 24)
	ring.material_override = P.mat(Color(1.0, 0.85, 0.3, 0.7), 0.4, 0.6)

func interact(_player: Node) -> void:
	var main := get_tree().get_first_node_in_group("main")
	if main == null:
		return
	if mode == "enter":
		main.enter_building(key)
	else:
		main.exit_building(key)
