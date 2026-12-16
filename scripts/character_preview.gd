class_name CharacterPreview
extends Control
## Shows a character by stacking the layers: skin, face, pants, shirt, hair.
## The skin layer is drawn in white and tinted with the skin colour.
## Size this node to a multiple of 16x32 (e.g. 32x64) so the pixels stay even.


func set_appearance(appearance: Dictionary) -> void:
	var look := CharacterParts.complete(appearance)
	%Skin.self_modulate = CharacterParts.skin_color(int(look.skin))
	%Hair.texture = CharacterParts.texture("hair", look.hair)
	%Shirt.texture = CharacterParts.texture("shirts", look.shirt)
	%Pants.texture = CharacterParts.texture("pants", look.pants)
