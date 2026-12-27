extends SceneTree
func _initialize():
	var file=FileAccess.open("res://build/Windows/Godot-LICENSES.txt",FileAccess.WRITE)
	file.store_line(Engine.get_license_text())
	for component in Engine.get_copyright_info():
		file.store_line("\n"+component.name)
		for part in component.parts:
			for credit in part.copyright: file.store_line(credit)
			file.store_line(part.license)
	var licenses=Engine.get_license_info()
	for name in licenses:
		file.store_line("\n"+name+"\n"+licenses[name])
	file.close()
	quit()
