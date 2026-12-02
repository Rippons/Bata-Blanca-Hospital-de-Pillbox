# Optimización de rendimiento — 1 dic 2026

## Qué se midió
Escenarios de `pruebas/medir_rendimiento_escenarios.gd` (3 corridas cada uno), en el mismo equipo y con el mismo script antes y después:
- **E1:** urgencias en hora pico (sala de espera llena y 3 camillas ocupadas), 10 s.
- **E3:** pasillo, la sala más grande, con sus NPC caminando, 6 s.
- **E2:** transición casa → hospital con fundido, 3 s.

Métricas de `Performance`: FPS, tiempo de proceso y de física, *draw calls*, primitivas y objetos dibujados por cuadro, y NPC que se mueven. Equipo: sin GPU (llvmpipe, renderizado por software) a 1440 × 810.

## Hallazgos (perfilado)
1. **Todo el hospital se dibujaba en cada cuadro.** Las 8 salas existen a la vez (separadas 1000 px en Y) y `Fondo` era un solo `Node2D` con los suelos de todas: como su rectángulo cubre todo el hospital, el motor nunca lo descartaba y enviaba miles de primitivas de salas que no se ven.
2. **NPC paseando fuera de cámara.** 31 `CharacterBody2D` ejecutaban `move_and_slide()` y animaban su figura aunque estuvieran en otra sala.
3. **`_process` vacío.** Cada `Personaje` tiene un `EfectoOlor` que corría `_process` en cada cuadro aunque no hubiera olor (≈30 nodos).
4. Los scripts del juego no son el cuello de botella: el HUD y el hospital gastan unos 0,2 ms por cuadro cada uno.

## Cambios
| Cambio | Archivo |
|---|---|
| El fondo se reparte en un trozo (`Node2D`) por sala; el motor descarta los trozos fuera de pantalla | `scripts/fondo.gd` |
| Un NPC que solo pasea y está fuera de la cámara no mueve su cuerpo ni anima su figura | `scripts/npc.gd` |
| `EfectoOlor` solo procesa cuando hay olor | `scripts/personaje.gd` |

## Resultados (promedio de 3 corridas)
| Escenario | Métrica | Antes | Después | Cambio |
|---|---|---|---|---|
| E1 · Urgencias en hora pico | FPS promedio | 14.2 | 14.1 | -0 % |
| E1 · Urgencias en hora pico | Tiempo de proceso (ms) | 78.7 | 79.8 | +1 % |
| E1 · Urgencias en hora pico | Tiempo de física (ms) | 2.73 | 3.34 | +22 % |
| E1 · Urgencias en hora pico | Draw calls por cuadro | 113 | 96 | -15 % |
| E1 · Urgencias en hora pico | Primitivas por cuadro | 7416 | 2646 | -64 % |
| E1 · Urgencias en hora pico | Objetos dibujados por cuadro | 3283 | 897 | -73 % |
| E1 · Urgencias en hora pico | NPC moviéndose | 13.3 | 2.7 | -80 % |
| E3 · Pasillo (sala más grande) | FPS promedio | 14.6 | 14.7 | +1 % |
| E3 · Pasillo (sala más grande) | Tiempo de proceso (ms) | 75.5 | 77.6 | +3 % |
| E3 · Pasillo (sala más grande) | Tiempo de física (ms) | 2.98 | 2.55 | -14 % |
| E3 · Pasillo (sala más grande) | Draw calls por cuadro | 71 | 60 | -15 % |
| E3 · Pasillo (sala más grande) | Primitivas por cuadro | 6887 | 3221 | -53 % |
| E3 · Pasillo (sala más grande) | Objetos dibujados por cuadro | 3189 | 1357 | -57 % |
| E3 · Pasillo (sala más grande) | NPC moviéndose | 12.7 | 3.0 | -76 % |
| E2 · Transición casa → hospital | FPS promedio | 16.2 | 15.4 | -5 % |
| E2 · Transición casa → hospital | Tiempo de proceso (ms) | 100.6 | 93.7 | -7 % |
| E2 · Transición casa → hospital | Tiempo de física (ms) | 3.30 | 3.98 | +21 % |
| E2 · Transición casa → hospital | Draw calls por cuadro | 79 | 67 | -16 % |
| E2 · Transición casa → hospital | Primitivas por cuadro | 5461 | 2742 | -50 % |
| E2 · Transición casa → hospital | Objetos dibujados por cuadro | 2459 | 1101 | -55 % |
| E2 · Transición casa → hospital | NPC moviéndose | 18.0 | 4.3 | -76 % |
## Lectura
- La carga de dibujo baja mucho: **−50 % a −64 % de primitivas** y **−55 % a −73 % de objetos dibujados** por cuadro, y −15 % de *draw calls*. Los NPC que se mueven bajan de unos 13 a unos 3.
- En este equipo **los FPS no cambian** (≈14 a 15): sin GPU el costo dominante es rellenar 1440 × 810 píxeles por software, no la cantidad de primitivas ni los scripts. El tiempo de física varía entre corridas (2 a 5 ms) más que el efecto del cambio.
- Falta repetir la medición en un equipo con GPU (CP-40), donde la menor cantidad de primitivas sí debería notarse.

Datos crudos: `docs/rendimiento/optimizacion_antes_despues_2026-12-01.txt`.
