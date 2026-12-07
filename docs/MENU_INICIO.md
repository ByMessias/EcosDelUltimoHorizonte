> Documento de E11-A (histórico). La entrega actual 0.6.0-e11 completa mapa, reasignación y audio de campaña: ver [E11_INTERFAZ_AUDIO.md](E11_INTERFAZ_AUDIO.md). Sus pendientes al final describen aquella entrega, no el estado actual.

# Menú de inicio y pausa — E11-A

Versión **0.5.1-menu**, 2 de diciembre de 2026. Encargo del usuario: menú de inicio, controles y apartados habituales, con una entrada épica y sonido inmersivo. Es una subtarea de E11 sobre la campaña E09/E10; no completa por sí sola mapa, reasignación, audio de campaña o el resto de E11.

## Entrada y presentación

El juego comienza en `scenes/title_screen.tscn`. Una entrada de 2,8 s presenta el título, las ruinas y un motivo de resonancia, con fundido y sonido de ascenso. Enter, A, clic o volver permiten saltarla. El modo de movimiento reducido la omite. Al iniciar la partida, imagen y música del título se atenúan durante 0,3 s.

El menú utiliza el fondo y núcleo ya integrados en el proyecto. Su interfaz trabaja a 640×360 sobre una capa a escala 0,5, manteniendo la resolución de mundo 320×180 y el tamaño de ventana del proyecto. Se revisó a 960×540. La decoración respeta movimiento reducido; no hay destellos de pantalla completa.

La composición principal es editable en la vista 2D de Godot abriendo **`scenes/ui/game_menu.tscn`**: fondo, título, subtítulo, ilustración, botones y panel. La introducción queda oculta en el editor para facilitar el diseño; el script la activa al ejecutar. Las filas de controles y opciones se generan desde sus datos y acciones.

## Apartados funcionales

| Apartado | Comportamiento |
|---|---|
| Continuar | Solo se habilita si existe una principal o copia válida. Inspeccionar el menú no escribe ni migra la campaña. Al elegir continuar, se carga el checkpoint. Una decisión pendiente regresa a S18; un epílogo confirmado vuelve a la instantánea S16 y conserva finales vistos. |
| Nueva partida | Si existe campaña o copia, pide confirmación. Cancelar conserva sus bytes. Confirmar archiva primero los archivos existentes y valida una nueva campaña y copia antes de entrar en S01. También conserva datos ilegibles antes de reemplazarlos tras confirmación. |
| Controles y cómo jugar | Lista acciones, teclado/ratón y mando. Las teclas se consultan del InputMap; se añaden explicaciones breves de salto, carga, Eco, Ancla y diario. El panel tiene desplazamiento de texto. No es todavía una interfaz de reasignación. |
| Opciones | Volumen general, música, efectos, pantalla completa, movimiento reducido, asistencia al 50 % de daño y Ancla por pulsación. Los cambios se guardan automáticamente. |
| Créditos | Equipo de Ecos, integración, Godot, GUT y procedencia del sonido original. No se inventan nombres individuales pendientes de confirmar. |
| Salir | Cierra desde el título. Desde pausa pide confirmar para informar de la vuelta posterior al checkpoint. |

Esc/Menú durante el juego abre la pausa con Reanudar, Volver al inicio, Controles, Opciones, Créditos y Salir. Los diálogos y la elección de final conservan su propia interacción; el menú de pausa no se abre sobre ellos. Navegar por las subpáginas mantiene la simulación pausada. Esc/B vuelve primero a la página principal de pausa y después reanuda.

La vuelta al inicio informa de que continuar usará el último checkpoint. No fuerza una nueva victoria, descanso o recompensa al salir al título.

## Música, efectos y opciones

Audio original generado por `tools/generate_menu_audio.py`, sin grabaciones ni música de terceros. Archivos y procedencia en `assets/ui/PROCEDENCIA.md`.

- Ambiente estéreo de 32 s en bucle: capas armónicas menores, pulso grave y campanas, con retardos estéreo.
- Ascenso y señal de entrada de 2,8 s.
- Sonidos breves de foco y confirmación; al terminar de arrastrar un volumen se oye una confirmación.

Los buses Master, Music y SFX aplican volúmenes independientes y permiten silenciar a cero. Se comprobó que los recursos cargan y que los buses responden; la escucha y mezcla subjetiva del usuario siguen formando parte de la revisión. El backend headless no reproduce audio; las pruebas en ese modo validan los datos y estados, y la ejecución gráfica inicia los reproductores.

Preferencias: `user://menu_settings.cfg`. Ancla reutiliza `user://anchor_options.cfg`, para mantener compatibilidad con G/arriba y los ajustes previos. La música del menú se detiene al entrar en la campaña; este trabajo no añade todavía ambientes ni música de juego en las salas.

La asistencia multiplica el daño entrante de Nero por 0,5 y no altera flags, objetos o requisitos de final. La prueba de comportamiento recibe un golpe real de 10 y confirma 5 de daño. F8 en la campaña usa el mismo ajuste persistente de movimiento reducido. El volumen no cambia el modo de ventana cuando no hace falta.

## Partidas y seguridad de Nueva partida

La ruta normal sigue siendo `user://campaign_e06_debug.json`. El menú lee el validador existente; no modifica archivos por abrir la pantalla, consultar controles o navegar por opciones.

Antes de reemplazar, Nueva partida copia principal, copia anterior y `.schema1` cuando existen a una carpeta nueva `campaign_backups/new_game_<marca>/` junto al guardado y comprueba sus hashes. No borra esas copias archivadas. La nueva campaña se escribe primero como temporales validados y se confirma como principal/copia. Si la conservación o escritura falla, el menú informa y no inicia la partida.

Continuar conserva la recuperación y migración ya implementadas. Una principal corrupta con copia válida permite continuar desde esta última; si ambas son inválidas, Continuar queda deshabilitado y Nueva partida requiere confirmación antes de reemplazar.

## Probar y editar

- F5 abre el título principal. `scenes/menu_review.tscn` ofrece un menú con archivos de ensayo separados de la campaña normal; se puede ejecutar con F6.
- `entregas/Ecos-Menu.exe` abre el menú normal y la campaña existente.
- `entregas/Probar-Menu.cmd` usa una carpeta de pruebas nueva en cada arranque, útil para revisar Nueva partida sin la campaña normal.
- Para compartir, usar el ZIP Windows 0.5.1 de `entregas/Compartir/`. Incluye el ejecutable y un LEEME, sin instalar Godot.

Revisión manual recomendada: saltar y dejar terminar la introducción; consultar controles y desplazarse por el panel; silenciar música/efectos por separado; salir y volver para comprobar persistencia; cancelar Nueva partida; abrir la pausa y regresar de sus páginas; reanudar sin adelantar los ataques durante la pausa. Probar una continuación desde S18 y desde un epílogo en un archivo de ensayo.

## Verificación

`./tools/verify_menu.ps1 -Export -Render` importa, ejecuta la regresión completa, captura nueve pantallas, exporta Windows y comprueba menú y finales en el binario. Evidencias y resultados en `docs/evidencias/MENU_INFORME.md`.

Pendientes: valoración de la música y la entrada, mando físico, pantallas con otras proporciones y mediciones de rendimiento. La edición visual de mapas no forma parte de este encargo. E11 permanece parcial: faltan su mapa funcional, reasignación, audio de campaña y la revisión completa de opciones/entrega.
