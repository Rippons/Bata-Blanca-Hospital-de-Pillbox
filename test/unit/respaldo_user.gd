## Respalda y restaura los archivos de user:// que tocan las pruebas unitarias,
## para no borrar la partida, los ajustes ni la tabla de quien las corre.
extends RefCounted

const ARCHIVOS := ["user://partida.json", "user://ajustes.cfg", "user://puntuaciones.json"]
var _copias := {}


func guardar() -> void:
	for ruta in ARCHIVOS:
		_copias[ruta] = FileAccess.get_file_as_bytes(ruta) if FileAccess.file_exists(ruta) else null
		if FileAccess.file_exists(ruta):
			DirAccess.remove_absolute(ruta)


func restaurar() -> void:
	for ruta in ARCHIVOS:
		if FileAccess.file_exists(ruta):
			DirAccess.remove_absolute(ruta)
		if _copias.get(ruta) != null:
			var f := FileAccess.open(ruta, FileAccess.WRITE)
			f.store_buffer(_copias[ruta])
			f.close()
