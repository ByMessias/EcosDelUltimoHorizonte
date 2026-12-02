# E02 — Nero y cámara, revisión 1

Fecha: 2026-10-24. Estado: pendiente de revisión humana. Dependencia E01 aceptada por el usuario: «Todo funciono, puedes proseguir con la siguiente etapa». No se inicia E03. Git main, sin commit; se conserva el índice previo de E01 y no se configura autor ni remoto.

## Cambios

- scripts/nero.gd y scenes/nero.tscn: CharacterBody2D con colisión de 12 × 24, salto variable, margen de borde, pulsación anticipada, esquiva terrestre y cámara con límites. Silueta geométrica provisional, sin arte generado.
- scripts/movement_settings.gd y resources/nero_movement.tres: recurso ajustable en inspector. Velocidad 180 px/s, gravedad 1200, impulso 390, margen 0,10 s, memoria 0,12 s, corte de salto a 45 % del impulso. Esquiva 300 px/s durante 0,30 s, ventana inicial 0,10 s y recarga 0,55 s medida desde el final. Velocidad de esquiva y corte son propuestas de ajuste de E02; no cambian alcance.
- scripts/movement_room.gd y scenes/e02_movement.tscn: sala de ensayo de 1600 px, escalones, huecos de 60/80 px, plataformas, techo bajo, paredes y recuperación al inicio sin daño ni guardado. No son salas de campaña.
- project.godot: inicio en E02 y acciones A/D, Espacio, Mayús, palanca izquierda, A/B; R/Vista reinicia la sala. Cámara con suavizado 8 y límites para no perder al personaje. Resolución base conservada.
- tests/test_e02.gd: nueve casos de comportamiento y entradas, además de los dos casos previos E01. tools/verify.ps1 exporta a un nombre de etapa para conservar el ejecutable E01.
- docs/ESTADO.md: aceptación E01 y revisión E02. tool_versions.json: estado de revisión actualizado; versiones sin cambios.

## Verificación ejecutada

Comando final: ./tools/verify.ps1 -Export (Godot estándar 4.7.2 y GUT 9.7.1). Importación sin errores; 11/11 tests, 27 aserciones. Véase E02_final.log. Casos: pared/esquina y salida, recuperación de caída, salto sin doble salto, recorte al soltar, margen tras borde y caducidad, buffer antes de aterrizar y caducidad, esquiva y recarga, rechazo aéreo, caducidad de invulnerabilidad, mapeo de ambas entradas, distancia equivalente con eventos sintéticos teclado/palanca, techo bajo y seguimiento de cámara.

La prueba de buffer descubrió estado de suelo obsoleto tras reset_to: se corrigió descartando ese estado durante el primer paso tras reubicar. El primer caso de esquiva empezó antes de que el personaje terminara de aterrizar; se corrigió la preparación del test. E02_tests.log conserva una ejecución intermedia; el registro definitivo es E02_final.log.

Exportación: entregas/Ecos-E02.exe. Ejecutado fuera del editor con --headless -- --e02-smoke: instancia sala, aterriza, avanza y salta durante pasos físicos; imprime E02_EXPORT_MOVEMENT: PASS y sale 0. Prueba de arranque y comportamiento básico exportado; no sustituye recorrido completo manual.

Ejecución gráfica del proyecto mediante Godot --path RUTA -- --e02-capture: salida 0 y captura E02_sala.png obtenida del viewport. Inspección de la imagen: silueta contrastada, pies alineados con colisión y texto legible; no es validación completa de animación ni del recorrido. No se utilizó MCP en E02 ni se modificó su configuración.

Las pruebas usan APPDATA aislado de tools/verify.ps1; no hay operaciones sobre partidas reales. No se ejecutaron pruebas físicas con mando, recorrido humano completo ni rendimiento. Eventos sintéticos no acreditan un dispositivo físico. No se declaran esos criterios aprobados automáticamente.

## Recorrido manual (menos de cinco minutos)

1. Abrir entregas/Ecos-E02.exe o project.godot y F6 en scenes/e02_movement.tscn. Comprobar A/D y palanca, Espacio/A, Mayús/B; R/Vista reinicia.
2. Caminar contra la pared izquierda y separarse; subir los tres escalones. Comparar salto con toque corto y manteniendo; pulsar de nuevo en el aire no debe dar otro impulso.
3. Saltar los huecos de 60 y 80 px. Probar pulsar justo tras abandonar un borde y justo antes de aterrizar. Dejarse caer: volver al inicio sin atasco.
4. Usar esquiva en suelo, intentar repetir antes de recargar e intentar en aire; comprobar que no atraviesa los bloques. Avanzar por las plataformas hasta el techo bajo, saltar debajo y salir hacia ambos lados.
5. Llegar al extremo derecho y regresar. La cámara debe mostrar las llegadas y al personaje sin perderlo al saltar. Repetir con mando físico. Registrar nombre, fecha, dispositivo, errores y aceptación o correcciones en ESTADO.md.

Pendientes humanos: respuesta y tolerancias, ausencia de atasco en todo el recorrido, equivalencia con mando real, escala provisional de Nero y lectura a resolución objetivo. No hay fallos automáticos pendientes conocidos. No se implementaron combate, daño, Ecos, guardado, doble salto ni otras habilidades.

Referencia técnica consultada: [CharacterBody2D y move_and_slide](https://docs.godotengine.org/en/latest/tutorials/physics/using_character_body_2d.html). Se usa el motor fijado; no se actualizan dependencias.

SHA256 de Ecos-E02.exe: BF29ABC7D0BEFD1F551B6E92AF255F59886679F42ADA0A5F43BEBD2C8CD7FA6B.
