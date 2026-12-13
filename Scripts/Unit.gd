extends Node2D

func setup(card):
	var art = card.get_node("CardArt")
	$CardArt.texture = art.texture
	$CardArt.region_enabled = art.region_enabled
	$CardArt.region_rect = art.region_rect
	$DamageLabel.text = card.get_node("CardDamage").text
	$HealthLabel.text = card.get_node("CardHealth").text


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
