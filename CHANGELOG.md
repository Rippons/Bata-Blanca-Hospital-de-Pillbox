# Registro de cambios

Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y versionado semántico ([SemVer](https://semver.org/lang/es/)).
Cada versión tiene su tag y su release en GitHub con los builds de Linux y Windows.

## [2.0.0] - 2026-12-03

### Agregado
- 31 pruebas unitarias con GUT 9.5.0 en `test/unit/` (PR #6).
- Documentación del parcial: documento 2.0, ADR-001 a ADR-008, diagramas, evidencias y resultados del playtesting (PR #3 y este release).
- Escenario del pasillo y métricas de dibujo en `pruebas/medir_rendimiento.tscn`.

### Cambiado
- Rendimiento: el fondo se divide en un trozo por sala, los NPC que pasean fuera de cámara no se mueven y el efecto de olor solo procesa cuando hay olor; entre 50 % y 64 % menos primitivas por cuadro (PR #7).
- Los presets de exportación excluyen `test/` y `addons/gut/`.

La 2.0.0 marca la entrega final del parcial (documento 2.0). No cambia el formato de la partida guardada: una partida de la 1.x se puede continuar.

## [1.2.0] - 2026-12-03

### Agregado
- Charco resbaladizo en el pasillo: un `Area2D` que le quita fricción a Walter (PR #4).
- Pantalla Capítulos: los cinco rangos funcionan como niveles que se desbloquean al ascender y se pueden volver a jugar (PR #5).

### Corregido
- Una prueba automática fallaba a veces cuando una charla opcional gastaba tiempo.

## [1.1.0] - 2026-12-01

### Agregado
- Menú de pausa (Esc o P) con continuar, reiniciar el día, opciones y volver al menú.
- Opciones con volumen General, Música y Efectos sobre los buses Master, Musica y SFX; se guardan en `user://ajustes.cfg`.
- Menú principal con Mejores turnos, Opciones y Créditos.
- Derrota: 7 errores en un día con reputación menor a 50 despiden a Walter (con 50 o más, amonestación de −10).
- Tabla local de los 10 mejores turnos en `user://puntuaciones.json`.

### Corregido
- El texto de la máquina de bebidas energéticas mostraba un error de formato.
- Un `partida.json` dañado dejaba un error de JSON en el Debugger y habilitaba Continuar (PR #1).

### Cambiado
- `.gitattributes` y plantilla de pull request (PR #2).

## [1.0.0] - 2026-12-01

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

### Corregido
- Autos del exterior en reversa y carriles superpuestos.
- Nombres de las apps del celular superpuestos.
- Diego se trababa con Walter y la cámara no seguía la cinemática de la broma.
- Doña Luz no conversaba al hablarle.
- El Dr. Vance aparecía fuera de la pantalla.
- El paciente cambiaba de aspecto al pasar a la camilla (hallazgo de playtesting).

### Cambiado
- La energía se acababa muy rápido según el playtesting: se agregaron las bebidas energéticas de la cafetería (máximo 3 por día).
- Más historias y conversaciones de los NPC a partir de las opiniones del playtesting.

### Limitaciones conocidas
- No hay tres niveles separados: la progresión es por cinco rangos.
- El build de Windows no se ha probado en un equipo con Windows.

[2.0.0]: https://github.com/Rippons/Bata-Blanca-Hospital-de-Pillbox/compare/v1.2.0...v2.0.0
[1.2.0]: https://github.com/Rippons/Bata-Blanca-Hospital-de-Pillbox/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/Rippons/Bata-Blanca-Hospital-de-Pillbox/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/Rippons/Bata-Blanca-Hospital-de-Pillbox/releases/tag/v1.0.0
