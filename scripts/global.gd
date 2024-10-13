extends Node

var classifica = []
var tempo = "00.00.00"
var posizione = "1st"
var p1 = 0
var lod = 0.0
var n_enemies = 1
var tipo_livello = 0
var camera_dentro = true
var can_yaw = false
var max_speed = 60.0
var speed = 0.0
var audio: Vector3 = Vector3(70.0, 70.0, 70.0)
var vsync = 0
var go = false
var laps = 1

func make_classifica():
	var nomi = ["Rares", "Miriam", "Luca", "Giulia", "Marco", "Sofia", "Andrea", "Chiara", "Matteo", "Elena", "Francesco", "Valentina", "Alessandro", "Martina", "Davide", "Serena", "Riccardo", "Federica", "Stefano", "Alessia", "Simone", "Michela"]
	
	var s = "Classifica :\n"
	
	for x in range(min(Global.n_enemies + 1, len(classifica))):
		if x != p1:
			s += nomi[randi() % len(nomi)] + "\n"
		else:
			s += "tu\n"
	return s
