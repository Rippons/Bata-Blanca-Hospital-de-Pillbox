# Resultados del playtesting

Las sesiones fueron informales: los testers jugaron el build de la época y comentaron lo que notaban mientras un integrante del grupo observaba. No se aplicó el protocolo completo de `protocolo_y_plantillas.md` (tareas cronometradas, tasa de éxito y cuestionario SUS), así que no hay cifras de usabilidad. Las fechas exactas no se registraron; los cambios que salieron de cada sesión sí están en el historial de `main`.

## Testers externos

| ID | Tester | Relación | Hallazgo | Cambio | Commit |
|---|---|---|---|---|---|
| PT-01 | Mariana León | Familiar de un integrante | La energía se acababa muy rápido | Bebida energética en la cafetería (+15 % de energía); después, máximo 3 por día | `0e7561e` (18 nov 2026), `c988fc4` |
| PT-02 | Frank Arciniegas | Familiar de un integrante | A los NPC les faltaba algo más | Historias y conversaciones nuevas: Zacarías y la oficial Dakota, Wilder y Salgado, Rhea Pawlak y Reyes; más etapas de diálogo | `b6a43a6` (17 nov), `97eb4ea` y `d6406ef` (18 nov) |
| PT-03 | Jeison Jiménez | Estudiante de la UDES | Los pacientes cambiaban de aspecto al pasar a la camilla | El paciente conserva su aspecto en la camilla (DEF-13) | `78f8230` (18 nov 2026) |

## Opiniones por Discord

Además se mostró el juego a más de 5 personas en servidores de Discord (sin registrar nombres). Sus opiniones fueron sobre todo ideas de contenido: más historias, más personajes y más situaciones en el hospital. Varias se tomaron para las iteraciones I2 e I3 (historias secundarias, médicos nuevos, eventos del hospital).

## Pruebas del equipo

El resto de las pruebas las hizo el propio equipo, apoyado en la prueba automática (`pruebas/prueba.tscn`) y en las pruebas unitarias con GUT (`test/unit/`).

## Limitaciones

- Una sola ronda, no dos, y con 3 testers externos identificados en lugar de 5.
- Sin tasa de éxito ni SUS: RNF-04 queda sin medir.
- Las personas de Discord no se pueden identificar ni contactar de nuevo.
