extends Node

signal score_update

var player

var score:= 0:
	set(value):
		score = value
		score_update.emit(value)
