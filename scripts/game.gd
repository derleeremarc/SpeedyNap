extends Node
## Globaler Spielzustand (Autoload "Game").

signal treats_changed(value: int)
signal sleep_changed(value: float)
signal wave_changed(wave: int, total: int)
signal game_over
signal shake_requested(amount: float)

const MAX_SLEEP := 100.0
const START_TREATS := 150
const TOTAL_WAVES := 10

var treats := 0
var sleep := MAX_SLEEP
var wave := 0
var over := false

const FOOD_SLEEP := 30.0

var food_bought := 0

var fx_layer: Node2D
var speedy = null
var path_curve: Curve2D


func reset() -> void:
	treats = START_TREATS
	sleep = MAX_SLEEP
	wave = 0
	over = false
	food_bought = 0
	Engine.time_scale = 1.0
	treats_changed.emit(treats)
	sleep_changed.emit(sleep)
	wave_changed.emit(wave, TOTAL_WAVES)


func add_treats(amount: int) -> void:
	treats += amount
	treats_changed.emit(treats)


func spend(amount: int) -> bool:
	if treats < amount:
		return false
	treats -= amount
	treats_changed.emit(treats)
	return true


## Stört Speedys Schlaf. Bei 0 wacht er auf -> Game Over.
func disturb(amount: float) -> void:
	if over:
		return
	sleep = maxf(0.0, sleep - amount)
	sleep_changed.emit(sleep)
	if sleep <= 0.0:
		over = true
		game_over.emit()


## Nassfutter wird mit jeder Dose teurer.
func food_cost() -> int:
	return 40 + food_bought * 30


## Speedy schläft wieder tiefer (z.B. nach Nassfutter).
func restore(amount: float) -> void:
	if over:
		return
	sleep = minf(MAX_SLEEP, sleep + amount)
	sleep_changed.emit(sleep)


func shake(amount: float) -> void:
	shake_requested.emit(amount)
