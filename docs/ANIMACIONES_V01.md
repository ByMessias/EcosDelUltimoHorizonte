# Animaciones V01 — 0.4.1-anim-v01

Encargo del usuario: mejorar todas las animaciones del protagonista y los enemigos para dar fuerza y atractivo al movimiento. Es una subtarea visual autorizada sobre E08. No equivale a aceptar E08 ni a iniciar E09. Entrega pendiente de revisión humana.

## Qué se entrega

Se reutilizan los atlas normalizados del equipo, sus ocho columnas, pivotes y transparencias. No se sustituyen los sprites ni se generan imágenes nuevas. El dibujo adicional usa GDScript y primitivas de Godot, sin plugins nuevos.

| Actor/acción | Presentación implementada |
|---|---|
| Nero en reposo y carrera | Respiración leve, transferencia de peso, sombra de apoyo y polvo al correr. Los pies siguen anclados al origen del cuerpo. |
| Salto y caída | Estiramiento al despegar, postura de caída, polvo y compresión breve al aterrizar, detectados desde la física real. |
| Esquiva | Inclinación, compresión, polvo de salida, tres copias desvanecidas como máximo y línea de velocidad. Las copias quedan en el mundo. |
| Combo básico | Arco que recorre la trayectoria durante los 0,12 s activos; el segundo golpe invierte el recorrido; brillo en el extremo y chispas solo al aceptar un impacto. |
| Cargado/H1 | Tres poses progresivas de preparación, aro de carga y partículas que convergen. Descarga dorada, impacto y onda corta. La carga sigue durando 0,6 s. |
| Daño y muerte de Nero | Reacción corporal y tinte coral al perder salud; ciclo de muerte del atlas sin volver al reposo. No retrasa la reaparición normal. |
| Curación | Anillo de progreso y partículas ascendentes; pequeña expansión cuando el sistema confirma la curación. Se conserva la cancelación y el coste existentes. |
| Pulso de Eco | Dos ondas concéntricas al activar un Eco realmente; una onda menor en modo reducido. |
| Acechador | Anticipación que progresa en poses, inclinación de salto, estela, polvo de aterrizaje, daño, recuperación y residuo de muerte. |
| Centinela | Respiración, marcha pesada, preparación y barrido que recorre su arco durante la ventana real de ataque. |
| Guardián | Preparación, impulso de estocada, bloqueo con chispas, ruptura con onda dorada, recuperación, daño y muerte. El escudo acompaña la postura y desaparece cuando se rompe. |
| Devorador | Marcha, aviso, ataque cercano, vínculo con halo coral y paquetes de energía, recuperación, daño y muerte. El depósito acompaña la postura; el vínculo respeta la oclusión real. |
| Orun, Lyra, Veya y figura de Mara en las salas | Respiración y balanceo leve anclados a los pies. Son figuras recortadas de una sola imagen; este movimiento no incorpora ciclos nuevos de caminar o hablar. |
| Mara y Horizonte en el visor | Se pulen respiración, desplazamiento visual, órbitas, carga de sondas y núcleo de las vistas previas. Sus patrones jugables y sincronización definitiva siguen correspondiendo a E09. |

Los arcos representan movimiento del arma, no sustituyen las consultas de daño. Los enemigos siguen mostrando el aviso cuando reciben un golpe que no cancela lógicamente su ataque. No se ha añadido congelación de la simulación, cámara temblorosa ni destellos de pantalla completa.

## Separación entre presentación y juego

`actor_art.gd` consulta el estado existente y calcula desplazamientos, inclinación y escala **solo al dibujar**. `motion_fx.gd` mantiene partículas y ondas en coordenadas de mundo sin nodos físicos. Las notificaciones incorporadas en combate anuncian liberaciones, impactos aceptados y curación completada; no cambian la lógica que decide esos resultados.

Se conservan daños, cadencias, ventanas, velocidades, colisiones, invulnerabilidad, energía, IA, salas, misiones, guardado y recompensas. La muerte del enemigo sigue retirando su colisión inmediatamente; la imagen restante vive 0,5 s en un nodo sin cuerpos físicos, como antes.

Los efectos se pausan con la escena. Las estelas se limpian al cambiar de sala o aparecer lejos de la posición anterior. Los contenedores tienen límites por actor y liberan los elementos caducados. El límite no equivale a una medición de rendimiento en hardware objetivo.

## Parámetros ajustables

Archivo: `resources/motion_settings.tres`, con propiedades expuestas por `scripts/presentation/motion_settings.gd`.

| Propiedad | Valor inicial / propósito |
|---|---|
| intensity | 1,0; escala poses y cantidad de partículas |
| reduced_motion | false; F8 alterna este ajuste compartido durante la sesión |
| afterimage_limit | 3 copias por actor; duración individual 0,16 s |
| particle_limit | 32 partículas por actor; hasta tres ondas de impacto simultáneas |
| hero_color | Cian `#8ae0ce` |
| heavy_color | Dorado `#f6cc72` |
| enemy_color | Coral `#e29c79`; diferencia drenaje y daño del Ancla cian |

F8 suprime inclinación, compresión y estelas, limita partículas nuevas y simplifica los efectos continuos. Conserva las poses del atlas, los avisos y la información necesaria para combatir. No escribe una preferencia en el guardado; el menú persistente de accesibilidad sigue pendiente en E11.

## Cómo revisar

1. Abrir `entregas/Probar-Animaciones.cmd`. Recorre automáticamente 17 muestras con acciones del sistema real y datos de prueba aislados.
2. Tab avanza y detiene el cambio automático; Shift+Tab retrocede. R repite la acción seleccionada. F8 permite comparar la presentación reducida.
3. Revisar carrera, salto y aterrizaje; comprobar que los pies apoyan, las estelas se disuelven y los efectos no ocultan el borde del suelo.
4. Revisar combo y cargado: preparación, contacto y recuperación deben leerse como una secuencia; H1 debe romper el escudo y retirar su pieza visual.
5. Revisar enemigos: reconocer el aviso antes del golpe y su recuperación después. Distinguir vínculo coral de Ancla cian y comprobar pared/esquiva al jugar.
6. Abrir `entregas/Jugar-Animaciones.cmd`: partida aislada desde S08 con H1/H3. Probar manualmente Guardián, Devorador y combinación en S11. Los controles completos siguen en README.md.
7. Si hace falta continuar la partida normal, abrir `entregas/Ecos-Animaciones.exe` directamente. Usa el guardado compatible de la base E08; los dos accesos anteriores usan partidas de revisión diferentes.

La página `docs/evidencias/ANIM_V01_MOVIMIENTO.html` reúne capturas muestreadas del motor. No sustituye la revisión de fluidez en el ejecutable. Para reportar un ajuste, indicar actor, acción, instante aproximado y qué se espera cambiar.

## Verificación y límites de la entrega

Ejecutar `./tools/verify_animations.ps1 -Export -Render`: importa, corre todas las pruebas con almacenamiento aislado, renderiza 17 secuencias, exporta Windows y arranca tres rutas del ejecutable. Versiones: Godot 4.7.2 y GUT 9.7.1, sin actualizaciones. Resultados y archivos cambiados: `docs/evidencias/ANIM_V01_INFORME.md`.

Quedan para revisión humana el gusto artístico, la comodidad de los efectos y el equilibrio percibido. No se declara prueba física de mando ni medición de rendimiento. Los nuevos ciclos dibujados para NPC de una sola imagen, los patrones de jefes, los menús persistentes y el sonido definitivo no se presentan como terminados. VIS-001 permanece abierta hasta concretar los detalles anteriores indicados por el usuario.
