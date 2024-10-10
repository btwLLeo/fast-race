extends Node

var classifica = []
var tempo = "00.00.00"
var posizione = "1st"
var p1 = 0

func make_classifica():
	var nomi = ["Rares", "Miriam", "Luca", "Giulia", "Marco", "Sofia", "Andrea", "Chiara", "Matteo", "Elena", "Francesco", "Valentina", "Alessandro", "Martina", "Davide", "Serena", "Riccardo", "Federica", "Stefano", "Alessia", "Simone", "Michela"]
	
	var s = "Classifica :\n"
	
	for x in range(len(classifica)):
		if x != p1:
			s += nomi[randi() % len(nomi)] + "\n"
		else:
			s += "tu\n"
	return s
