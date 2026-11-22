class_name BrickField
extends Node2D
## Steine der Klötzlikanone, die auf dem Boden liegen. Wer am Boden darüber läuft, tritt
## auf jeden Stein genau einmal. Die Steine liegen in einem Raster, damit auch mit
## hunderten Steinen und Gegnern nicht jeder gegen jeden geprüft werden muss.

const CELL := 32.0
const MAX_BRICKS := 400
const CHECK_EVERY := 0.1

var bricks: Array = []
var _cells := {}          ## Rasterzelle -> Steine
var _check_t := 0.0


## hit_id: Gegner, der schon den Volltreffer bekommen hat (tritt nicht auch noch darauf).
func add(at: Vector2, damage: float, life: float, color: Color, hit_id: int = 0) -> void:
	if bricks.size() >= MAX_BRICKS:
		_forget(bricks.pop_front())
	var cell := Vector2i((at / CELL).floor())
	var brick := {"pos": at, "damage": damage, "t": life, "color": color, "rot": randf() * PI, "cell": cell, "hit": {}}
	if hit_id != 0:
		brick["hit"][hit_id] = true
	bricks.append(brick)
	if not _cells.has(cell):
		_cells[cell] = []
	_cells[cell].append(brick)
	queue_redraw()


func _forget(brick: Dictionary) -> void:
	var list: Array = _cells[brick["cell"]]
	for i in list.size():
		if is_same(list[i], brick):
			list.remove_at(i)
			break
	if list.is_empty():
		_cells.erase(brick["cell"])


func _process(delta: float) -> void:
	if bricks.is_empty() or Game.over:
		return
	_check_t += delta
	if _check_t < CHECK_EVERY:
		return
	var keep: Array = []
	for b in bricks:
		b["t"] -= _check_t
		if b["t"] > 0.0:
			keep.append(b)
		else:
			_forget(b)
	bricks = keep
	_check_t = 0.0
	for n in get_tree().get_nodes_in_group("enemies"):
		var e := n as Enemy
		if e != null and not e.dead and not e.flying and not e.burrowed:
			_step_on(e)
	queue_redraw()


func _step_on(e: Enemy) -> void:
	var reach := e.radius + 8.0
	var lo := Vector2i(((e.position - Vector2(reach, reach)) / CELL).floor())
	var hi := Vector2i(((e.position + Vector2(reach, reach)) / CELL).floor())
	var id := e.get_instance_id()
	var damage := 0.0
	var touched := false
	for x in range(lo.x, hi.x + 1):
		for y in range(lo.y, hi.y + 1):
			for b in _cells.get(Vector2i(x, y), []):
				if e.position.distance_to(b["pos"]) > reach:
					continue
				touched = true
				if not b["hit"].has(id):
					b["hit"][id] = true
					damage += float(b["damage"])
	# Kinder werden gebremst, solange sie in den Steinen stehen, alle anderen nehmen Schaden
	if touched and (damage > 0.0 or e.type_id == "kids"):
		e.hit_by_brick(damage)


func _draw() -> void:
	for b in bricks:
		Brick.paint(self, b["pos"], 0.9, b["rot"], b["color"], clampf(float(b["t"]), 0.0, 1.0))
