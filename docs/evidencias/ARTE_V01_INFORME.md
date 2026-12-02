# ARTE-V01 — muestra visual integrada

2026-10-24. Versión de la entrega: arte-v01. Campaña conserva 0.2.0-e06-gray. Sin commit; índice de Git existente conservado. Pendiente de revisión humana. E07 no iniciada.

## Resultado

Sala independiente con fondo conceptual de ruinas tecnológicas y vegetación, suelo modular de prueba, Nero y Acechador con nuevas siluetas, Eco funcional y HUD mínimo. Reutiliza controlador, combate, IA y Eco existentes. No abre ni guarda campañas. No añade una sala al mapa V8.

El fondo generado se muestrea a la resolución del juego; no es arte modular definitivo y requiere adaptación a paleta y cuadrícula. Las poses de piernas de Nero son una prueba, no animación completa. El dibujo de Acechador y los efectos previos también requieren acabado. La terminal es decorativa. Revisión estética, mando físico y rendimiento sostenido siguen pendientes.

## Archivos

- assets/art_review/ruinas_fondo_v01.png y PROCEDENCIA.md: fondo y prompt completo; herramienta integrada imagegen.
- resources/art_review_palette.json: propuesta de paleta editable.
- scripts/art_review/nero_skin.gd, stalker_skin.gd, reference_room.gd: presentación aislada.
- scenes/art_review/nero_visual.tscn y sala_referencia.tscn: escenas nuevas.
- tools/ver-muestra-visual.ps1: arranque usando motor registrado y perfil aislado.
- docs/DIRECCION_ARTISTICA_V01.md, ESTADO.md y este informe: reglas, plan de producción y revisión pendiente.

No se modifican project.godot, escenas de campaña ni scripts de comportamiento compartidos.

## Comprobaciones ejecutadas

Motor: Godot 4.7.2.stable.official.ed1daf0bf. GUT 9.7.1. Se enumeraron herramientas de la sesión y no había MCP de Godot expuesto; se usó el ejecutable registrado, sin modificar puentes ni dependencias.

Todos los comandos se ejecutan desde la raíz con APPDATA apuntando al perfil aislado `.tools/test-profile`.

```powershell
& 'C:/Program Files/Godot/Godot_v4.7.2-stable_win64.exe' --headless --path . --import
& 'C:/Program Files/Godot/Godot_v4.7.2-stable_win64.exe' --headless --path . --quit-after 300 scenes/art_review/sala_referencia.tscn -- --art-smoke
& 'C:/Program Files/Godot/Godot_v4.7.2-stable_win64.exe' --headless --path . -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit
& 'C:/Program Files/Godot/Godot_v4.7.2-stable_win64.exe' --path . --quit-after 300 scenes/art_review/sala_referencia.tscn -- --art-capture
```

- Importación con perfil aislado: completada sin errores. Log ARTE_V01_import.log. Primera ejecución sin aislamiento encontró restricciones de configuración; repetida correctamente con perfil de pruebas.
- Smoke de la sala: ART_SMOKE_OK; carga, contacto con suelo, salto y activación de Eco alimentado. Log ARTE_V01_smoke.log.
- Regresión: 52/52 tests, 545 aserciones, 9 scripts; todos pasan. Log ARTE_V01_tests.log. Almacenamiento aislado.
- Render OpenGL real: captura guardada con código 0. Se inspeccionó la imagen, se corrigió posición/tamaño del texto inferior y se volvió a capturar. Log ARTE_V01_render.log; ARTE_V01_sala.png.
- Se corrigió un error inicial de tipo en draw_polygon usando draw_colored_polygon; no queda en la versión entregada.

La captura acredita que se ejecutó el render, no una partida manual completa ni una aprobación estética. No se exportó un ejecutable nuevo para esta muestra.

## Revisión manual necesaria

Abrir scenes/art_review/sala_referencia.tscn, F6. A/D, Espacio, Shift, E, clic y Q usan acciones existentes; R reinicia, H oculta HUD, V alterna fondo.

Confirmar o corregir ambiente, detalle, tamaño de Nero y claridad del Acechador. Probar salto sobre Eco y plataforma, ataque enemigo y reinicio. Revisar ventana 960 × 540 y otra proporción. Registrar nombre, fecha y cambios solicitados. Solo después extender el estilo a los kits de escenarios; no marcar E06 ni ARTE-V01 como aprobadas por las pruebas automáticas.
