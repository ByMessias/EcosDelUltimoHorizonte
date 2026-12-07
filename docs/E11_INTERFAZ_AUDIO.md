# E11 · Interfaz, audio y accesibilidad

Encargo del usuario: continuar con la etapa pendiente, el 2026-12-06. Se completa E11 sobre E11-A y la campaña existente. No se inicia E12. Resultado sujeto a revisión humana.

## Uso

- Tab / Vista abre el mapa y pausa la campaña. La misma entrada lo cierra; Esc/B vuelve a la pausa. No ofrece teletransporte.
- La pausa incorpora Mapa y Diario. El diario conserva la lista de encargos y añade el siguiente objetivo principal según el progreso real.
- Controles → Reasignar permite cambiar cada acción de teclado/ratón y mando por separado. Pulsar una celda, después la entrada nueva. Esc cancela la captura. Restaurar pide confirmación.
- Flechas, Enter, Esc y F8 permanecen reservados para navegación y salida segura. Esc también permite abrir la pausa aunque se reasigne su acción. Las acciones jugables rechazan asignaciones duplicadas; las acciones de interfaz conservan sus controles.
- Se admiten teclas físicas, tres botones de ratón, botones y ejes del mando (umbral de captura 0,75; zona muerta del juego conservada). LT y RT son reasignables. No se admiten combinaciones con Ctrl/Alt/Meta ni rueda de ratón.
- C conserva el atajo histórico de cargar checkpoint. Vista se dedica al mapa. La asignación de curación del mando se corrige a RB usando el enum de Godot 4; antes apuntaba al botón de sistema.
- Volúmenes independientes, asistencia y Ancla siguen funcionando. Se añade Destellos de impacto reducidos: atenúa chispas y elimina anillos; los avisos de peligro permanecen. Movimiento reducido sigue siendo independiente. Todos los diálogos y epílogos aparecen por escrito, sin voz que requiera subtítulos adicionales.

## Mapa y persistencia

El mapa es esquemático, no representa la geometría exacta de las plataformas. Contorno verde: sala actual. Diamante: último checkpoint. Interrogaciones: conexión inmediata sin explorar. Cruz: requisito pendiente. Discontinuas: atajos. La lista inferior muestra los nombres de salas conocidas.

Las visitas se guardan como `VISITED_Sxx` dentro de `progress.data.missions`, usando el guardado transaccional existente. No se crea otro estado de mapa ni se cambia el esquema. El dibujo consulta salas, puertas, requisitos y atajos reales. Abrir el mapa o diario no escribe la partida. Se registra cada sala nueva una sola vez al entrar. Si falla el guardado se conserva el anterior; no se cambia el criterio de final.

Una partida antigua no permite reconstruir con certeza su recorrido: solo se conocen la sala actual, su checkpoint y las visitas registradas a partir de esta versión. Las instantáneas de S16 restauran también sus visitas guardadas. No se inventa exploración anterior.

Las reasignaciones se guardan aparte, en `menu_settings.cfg.bindings`; las opciones permanecen en `menu_settings.cfg` y Ancla en su archivo existente. Los perfiles de pruebas mantienen sus rutas aisladas. Una escritura fallida deja la asignación anterior operativa. Los datos ilegibles o no compatibles vuelven a los controles originales.

## Audio

Cinco ambientes musicales originales, uno por sector, uno para arenas y otro para epílogos. Transición de 1,2 segundos entre pistas. Se añaden sonidos de movimiento, combate, daño, curación, activación efectiva de Ecos y avisos/victoria de jefes. Los sonidos observan acciones aceptadas y estados; no modifican reglas de combate.

Al pausar se suspende el audio de campaña y suena el menú. Los epílogos tienen música aunque su panel detenga la simulación. Al cerrar o volver al título se liberan los reproductores. Se limita la superposición a seis efectos y se evita repetir un mismo efecto en menos de 65 ms.

Recursos y niveles ajustables: `resources/campaign_audio.json`, `assets/audio/`. Procedencia: `assets/audio/PROCEDENCIA.md`. El audio del menú anterior se conserva. Esta es una mezcla inicial: la valoración de inmersión y equilibrio requiere escuchar jugando.

## Arquitectura y edición

- `scripts/ui/campaign_map.gd`: plano y lectura del progreso.
- `scripts/ui/journey_goal.gd`: siguiente objetivo según hitos existentes.
- `scripts/ui/input_bindings.gd`: validación, persistencia y aplicación mediante InputMap.
- `scripts/audio/campaign_audio.gd`: música y efectos; escena principal los instancia tras aplicar preferencias.
- `scenes/ui/game_menu.tscn` y `scripts/ui/game_menu.gd`: menú y páginas. El mapa no añade un editor visual de salas.
- `tests/test_e11.gd`: pruebas de comportamiento aisladas.
- `tools/verify_e11.ps1 -Export -Render`: importación, regresión, capturas, exportación y comprobaciones del ejecutable.

Se mantienen Godot 4.7.2 y GUT 9.7.1; no se añaden plugins. APIs consultadas en documentación oficial: [InputMap](https://docs.godotengine.org/en/stable/classes/class_inputmap.html), [AudioStreamPlayer](https://docs.godotengine.org/en/stable/classes/class_audiostreamplayer.html).

## Revisión manual antes de aprobar

1. Iniciar con `entregas/Probar-E11.cmd` (perfil separado) o F5 para la campaña normal.
2. Entrar al Canal, pulsar Tab y comprobar sala actual, regreso y exploración conservada al cargar. Consultar nombres y leyenda desplazándose por el panel.
3. Abrir Diario y comprobar el siguiente paso; avanzar un hito y revisar que cambia.
4. Reasignar salto a K, probarlo, cerrar y abrir el juego normal para comprobar persistencia. Intentar un duplicado, cancelar con Esc y restaurar.
5. Probar mando físico: caminar, saltar, Eco, RB, Vista, pausa y captura de botones/ejes. Revisar que el desplazamiento de los paneles resulta cómodo.
6. Escuchar los tres sectores, una arena y un epílogo; bajar Música y Efectos por separado y revisar ausencia de cortes molestos. Reanudar después de la pausa.
7. Comparar destellos reducidos y movimiento reducido, manteniendo legibles los avisos de daño.

Pendiente de revisión humana: respuesta de mando físico, escucha de la mezcla, comodidad y legibilidad en otras pantallas. Rendimiento medido y equipos alternativos corresponden a E14. El pulido artístico diferido y la auditoría de recursos provisionales se cierran en E12. No se presenta esta versión como entrega final.
