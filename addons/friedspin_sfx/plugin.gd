@tool
extends EditorPlugin

const AUTOLOAD_NAME := "SFX"
const AUTOLOAD_PATH := "res://addons/friedspin_sfx/sfx_player.gd"


func _enable_plugin() -> void:
	add_autoload_singleton(AUTOLOAD_NAME, AUTOLOAD_PATH)


func _disable_plugin() -> void:
	remove_autoload_singleton(AUTOLOAD_NAME)
