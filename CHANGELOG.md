# Registro de cambios

Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y versionado semántico ([SemVer](https://semver.org/lang/es/)).
A la fecha (2026-12-01) todavía no hay versiones publicadas como tag ni release en GitHub; todo lo siguiente está en `main` sin publicar.

## [Sin publicar]

### Agregado
- Rutina diaria de Walter en casa (bañarse, desayunar, vestirse, cenar, estudiar, dormir con alarma) y viaje al hospital a pie, en bicicleta o en auto.
- Hospital con recepción, pasillo, urgencias, vestidor, cafetería, dirección, consultorio y entrada de ambulancias.
- Pacientes con triaje en la sala de espera, examen con herramientas, diagnóstico, insumos del botiquín y botiquín rojo.
- Minijuegos clínicos: tomar el pulso, suturar y RCP; maniquí de práctica en el vestidor.
- Movimiento especial: correr con Shift si Walter compró los zapatos deportivos (gasta más energía).
- Más de 25 personajes con diálogos, respuestas, amistad e historias secundarias (Zacarías y Dakota, Wilder, Rhea y Reyes, Jinu y Sheyla, Gianna).
- Rival Dr. Bruno Vance con tema musical propio.
- Eventos del hospital (apagón, incendio, inspección, ambulancias dos veces por semana, accidente, ola de calor y otros) y cinemáticas narrativas.
- Cinco rangos (Interno → Director) con capacitaciones, ceremonia, pantalla «¡Ascendiste!» y final con créditos.
- Economía: sueldo por rango, arriendo, tienda en el celular, horas extra (guardia nocturna).
- Estrés: sube con el trabajo y baja con descanso, guitarra, llamadas y fin de semana.
- Celular en pantalla con apps (Chats, Tienda, Banco, Viajes, Agenda, Clima, Llamar).
- Guardado automático al dormir en `user://partida.json` y opción Continuar en el menú.
- `export_presets.cfg` para Linux y Windows (x86_64).
- Menú de pausa (Esc o P) con continuar, reiniciar el día, opciones y volver al menú.
- Opciones con volumen General, Música y Efectos sobre los buses Master, Musica y SFX; se guardan en `user://ajustes.cfg`.
- Menú principal con Mejores turnos, Opciones y Créditos.
- Derrota: 7 errores en un día con reputación menor a 50 despiden a Walter (con 50 o más, amonestación de −10).
- Tabla local de los 10 mejores turnos en `user://puntuaciones.json`.

### Corregido
- Autos del exterior en reversa y carriles superpuestos.
- Nombres de las apps del celular superpuestos.
- Diego se trababa con Walter y la cámara no seguía la cinemática de la broma.
- Doña Luz no conversaba al hablarle.
- El Dr. Vance aparecía fuera de la pantalla.
- El texto de la máquina de bebidas energéticas mostraba un error de formato.

### Limitaciones conocidas
- No hay tres niveles separados: la progresión es por cinco rangos.
- Un archivo de guardado dañado deja un error de JSON en el Debugger.
- El build de Windows no se ha probado en un equipo con Windows.
