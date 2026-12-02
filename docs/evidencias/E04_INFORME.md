# E04 — combate y guardado mínimo, revisión 1

Fecha: 2026-10-24. Estado: pendiente de revisión humana. E03 aceptada por el usuario mediante «Todo funciono, puedes proseguir con la siguiente etapa». E05 no iniciada. Git main sin commit; se conservan el índice previo y cambios E02/E03. Sin instalaciones, actualizaciones de motor, dependencias o configuración MCP.

## E04a: daño, ataques y curación

scripts/nero_combat.gd añade un componente hijo de Nero, usado en scenes/e04_combat.tscn. El controlador de movimiento permanece separado. scripts/combat_settings.gd y resources/combat_settings.tres exponen los valores V8: vida/Resonancia 100, golpes 10/15, cargado 25 tras 0,6 s, invulnerabilidad tras daño 0,8 s, curar 30 por 40 después de 0,9 s. Recuperación provisional entre ataques 0,26 s, ventana de combo 0,5 s y volumen de ataque 30 × 24, pendientes de ajuste humano.

Los ataques cortos se resuelven al soltar clic/X; mantener muestra una señal de carga. El segundo golpe debe entrar dentro de la ventana. Se consulta un volumen físico y se impide golpear a través de escenario. Cada objetivo recibe un impacto por acción; una acción que golpea varios enemigos devuelve solo 8 de Resonancia. El ataque aéreo conserva alcance y no rebota.

Curar exige suelo, vida incompleta y energía suficiente; cobra solo al completar. Movimiento, salto/esquiva, ataque o daño interrumpen la canalización sin cobro. Daño repetido durante la gracia o durante la protección inicial de esquiva se rechaza. La muerte se emite una vez y bloquea acciones hasta recuperar el checkpoint.

E04a se comprobó antes de avanzar: E04a_pruebas.log, 23/23 pruebas. Los casos posteriores amplían cobertura; el registro final prevalece.

## E04b: Acechador y Resonancia

scripts/stalker.gd, scripts/stalker_settings.gd y resources/stalker_settings.tres: Acechador con 30 de vida, anticipación agachada de 0,45 s con señal amarilla, salto, recuperación y daño 10. El cargado interrumpe sin añadir H1. El salto puede acertar una sola vez por ejecución. Los valores de velocidad y recuperación son provisionales y ajustables. Silueta geométrica, no sprite final.

Fuera de combate, tras cuatro segundos sin actividad de combate, la energía regenera 3/s hasta 30; no reduce una reserva superior a ese límite. La proximidad de un Acechador vivo dentro de su alcance mantiene el combate. scripts/echo_controller.gd puede usar el componente de combate como fuente de energía: no hay dos barras ni copias de Resonancia divergentes. En la sala E03 conserva su almacenamiento de ensayo. scripts/echo_platform.gd incluye enemigos en la comprobación de ocupación.

E04b se comprobó antes de E04c: E04b_pruebas.log, 26/26 pruebas, con daño real, varios objetivos, anticipación y contacto.

## E04c: persistencia y bucle integrado

scripts/save_store.gd escribe un sobre JSON con esquema 1, payload y checksum SHA256. Datos: checkpoint estable, objetos únicos y contenedores de progreso para atajos, jefes y misiones. Estos contenedores no implementan contenido de etapas posteriores. Los únicos checkpoints reconocidos ahora son E04_CP_START y E04_CP_MIDDLE, de ensayo; al producir campaña se ampliará el registro y se decidirá su migración.

Escribe campaign.json.tmp, cierra y valida; prepara y valida campaign.json.bak.tmp con la principal anterior válida y la sustituye por .bak; después reemplaza la principal con el temporal validado. La primera escritura deja también una copia válida del mismo estado. Si la principal está dañada y .bak es válida, no copia la principal dañada sobre esa copia. La carga ignora temporales sin confirmar, valida esquema, estructura, duplicados y checksum. Si ambas copias son inválidas, conserva los archivos y bloquea la demostración. No se considera probada la resistencia a cualquier corte eléctrico o fallo físico de disco.

scripts/campaign_progress.gd confirma cambios en memoria solo cuando la escritura ha tenido éxito. El archivo E04_ARCHIVE es único; recogerlo guarda sin mover el checkpoint. Descansar confirma el checkpoint y restaura recursos y enemigos. Cargar y morir reaparecen en checkpoint con recursos completos; la muerte conserva progreso único y los enemigos comunes vuelven. Los jefes no existen en esta etapa: no se declara probado su comportamiento de campaña.

scripts/combat_room.gd y scenes/e04_combat.tscn contienen una sola sala de ensayo: dos checkpoints, dos Acechadores, archivo único, Eco personal y franja de peligro de daño 10. No se construyeron salas S01–S06. El HUD muestra vida, energía, archivo y resultado del guardado, con señales provisionales de ataque, daño y curación. La pausa reutiliza el componente E03 y detiene curación y anticipación enemiga. El Eco se limpia y se bloquea durante la muerte.

project.godot inicia E04 y añade ataque, curación, interacción y continuar. Se fija el nombre de aplicación a «Ecos del Último Horizonte», sin sufijo de etapa, para que la ruta de campaña no cambie en cada entrega; las etapas anteriores no tenían partidas persistentes implementadas. Guardado normal: user://campaign.json y .bak, bajo la carpeta local de usuario que Godot asigna a ese nombre. No se añade nueva partida destructiva ni menú final: corresponden a E11.

## Comprobaciones

Comando final: ./tools/verify.ps1 -Export, con Godot estándar 4.7.2 y GUT 9.7.1. tools/verify.ps1 conserva APPDATA aislado en .tools/test-profile, importa, ejecuta todos los tests y exporta entregas/Ecos-E04.exe, manteniendo ejecutables anteriores.

E04c_pruebas.log registra la primera integración (31/31). E04_final.log es la evidencia final. Incluye regresiones E01–E03 y tests de daño, invulnerabilidad, combo, cargado, curación/interrupción, energía, ataques contra varios enemigos y pared, anticipación, muerte, reaparición, pausa, objetos únicos, carga, copia anterior, principal truncada, ambas copias inválidas, checksum alterado, datos rechazados y temporal interrumpido.

Las pruebas de persistencia crean una carpeta user://tests/e04_* distinta por caso y no borran archivos. Las pruebas de escena reciben una ruta aislada antes de entrar en el árbol. --e04-smoke y --e04-capture también fuerzan una carpeta de ensayo única, incluso al ejecutar fuera del verificador. No se corrompieron ni borraron partidas reales.

El ejecutable con --headless -- --e04-smoke prueba daño no acumulado, recogida, cambio de checkpoint, muerte, regreso con barras restauradas, continuación y ausencia de duplicación. Debe imprimir E04_EXPORT_LOOP: PASS y salir 0.

Se ejecutó gráficamente el proyecto con -- --e04-capture (salida 0); E04_sala.png proviene del viewport. La imagen muestra HUD y siluetas legibles. No se ejecutó recorrido humano completo, prueba con mando físico ni medición de rendimiento; la captura no los sustituye.

## Revisión manual (cinco minutos)

1. Abrir entregas/Ecos-E04.exe. A/D o palanca, Espacio/A y Mayús/B conservan movimiento; clic/X ataca, mantener 0,6 s carga; Q/RB cura; F/Y interactúa; C/Vista continúa desde disco; E/LT activa el Eco; Escape/Menú pausa.
2. Descansar con F/Y en el primer CP. Acercarse al Acechador, observar su señal y recibir un golpe: la vida baja una vez durante la gracia. Probar esquiva y ataque corto, segundo golpe rápido y cargado. No hay rebote ni enemigo adicional.
3. Con vida dañada, Q/RB y permanecer quieto hasta curar: +30 por 40; repetir moviéndose o recibiendo daño antes de completar: no cobra. Probar pausa durante carga/curación y reanudar.
4. Recoger el archivo en x=300 con F/Y y descansar en el CP central x=380. Dejarse golpear hasta morir (o usar la franja roja x=650–690): vuelve al CP, barras llenas, enemigos reaparecidos y archivo conservado. C/Vista o cerrar y volver a abrir debe conservarlo sin duplicar.
5. Probar el Eco personal con la misma barra y la regeneración fuera de combate. Repetir con mando físico. Registrar nombres, fecha, hallazgos y aceptación/correcciones en ESTADO.md antes de E05.

Para revisar recuperación no dañar la partida normal: reproducir los tests aislados de tests/test_e04_save.gd y tests/test_e04_loop.gd. La recuperación usa la instantánea anterior; puede retroceder el último cambio si solo estaba en la principal dañada. No oculta ese retroceso.

## Archivos y límites

Nuevos: componentes y recursos de combate/Acechador; save_store.gd, campaign_progress.gd, combat_room.gd, e04_combat.tscn; cuatro archivos test_e04_*.gd y UIDs generados. Modificados: project.godot, echo_controller.gd, echo_platform.gd, tools/verify.ps1, tool_versions.json y ESTADO.md. Evidencias E04a, E04b, E04c, final y captura en esta carpeta.

Pendiente humano: respuesta del combate, legibilidad de anticipación/carga/curación, dificultad, recorrido exportado y mando físico. Presentación provisional. Sin aprobación automática de E04 ni avance a E05. Sin credenciales, publicaciones o cambios de cuenta.

Fuentes técnicas: [FileAccess](https://docs.godotengine.org/en/4.5/classes/class_fileaccess.html), [DirAccess 4.7](https://docs.godotengine.org/en/4.7/classes/class_diraccess.html), [guardado Godot](https://github.com/godotengine/godot-docs/blob/master/tutorials/io/saving_games.rst). Las API se comprobaron con el motor fijado.

Resultado final: importación sin errores, 37/37 tests y 166 aserciones; exportación Windows y E04_EXPORT_LOOP: PASS, salida 0. Sin fallos automáticos pendientes conocidos. SHA256 de Ecos-E04.exe: 397EDA4AC60A56BC33007B8BF556B05F245EDE4C58AA6916986B2404E49DCD1C.
