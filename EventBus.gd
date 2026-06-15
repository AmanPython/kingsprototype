extends Node
# EventBus.gd — Global signal bus. Add as Autoload in Project Settings.

signal gold_collected(amount: int)
signal gold_changed(new_total: int)
@warning_ignore("unused_signal")
signal enemy_died

var total_gold: int = 0

func _ready() -> void:
	gold_collected.connect(_on_gold_collected)

func _on_gold_collected(amount: int) -> void:
	total_gold += amount
	gold_changed.emit(total_gold)

## Attempt to spend 'amount' coins. Returns true and deducts if player can afford it.
func try_spend(amount: int) -> bool:
	if total_gold >= amount:
		total_gold -= amount
		gold_changed.emit(total_gold)
		return true
	print("[EventBus] Not enough gold! Have %d, need %d" % [total_gold, amount])
	return false
