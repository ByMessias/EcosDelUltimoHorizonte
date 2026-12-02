# ARTE-V02 — recursos del equipo y presentación del juego

Versión: 0.2.1-art-v02. Fecha: 2026-10-25. Entrega pendiente de revisión humana. El usuario eligió aprovechar el arte de ecos-prueba-1 y conservar las mecánicas de V8. Esta guía sustituye la dirección candidata V01.

## Qué se ha integrado

La campaña de 18 salas muestra tres familias de escenario, terreno con textura, arquitectura decorativa, objetos, puertas, checkpoints y Ecos. Nero utiliza los fotogramas del equipo con escala uniforme. Acechador y Centinela conservan sus IA y reciben atlas adaptados. Orun y Lyra tienen figuras propias; Veya y Mara aparecen como figuras de referencia en sus marcadores de prueba, sin adelantar conversaciones o combates.

Los fondos del equipo se asignan así: Refugio a S01–S06, Galerías a S07–S12 y Ciudad Original adaptada como Asteria a S13–S18. Es una elección de presentación para revisión, no incorporación de otras cinco regiones. El detalle decorativo aún puede ajustarse tras jugar; se reutilizan módulos para respetar el presupuesto.

Hay una galería de siete páginas: atlas Nero; reparto; familias; jefes; epílogos; tema de interfaz; variantes enemigas. Permite revisar también los recursos futuros sin convertirlos en contenido funcional ya implementado.

## Qué permanece en la lógica existente

Se conservan geometría, capas físicas, velocidad, salto, esquiva en suelo, daño, coste/duración de Ecos, curación, carga, combo, salud, checkpoints, puertas, atajos, IDs y guardado. No se trasladaron los cuatro scripts del prototipo del equipo. Sus acciones de carrera separada, agacharse y dash aéreo no se añadieron a V8.

Los nuevos componentes gráficos leen al actor y al combate. La animación no decide cuándo hace daño una espada ni cuánto tarda una recuperación. La muerte enemiga elimina la colisión inmediatamente como antes y añade un residuo gráfico sin cuerpo físico durante medio segundo. Pausa detiene presentación y simulación; la interfaz sigue respondiendo.

Los scripts compartidos se tocaron para adjuntar presentación, emitir el pulso visual tras un Eco exitoso, crear residuos de muerte y reemplazar el dibujo provisional. Las funciones de simulación siguen comprobadas por la regresión y por pruebas nuevas que verifican que avanzar gráficos no altera relojes de combate.

## Escala y origen

- Se conserva resolución lógica 320 × 180 y ventana 960 × 540 con canvas_items; los recursos detallados se renderizan a la resolución de ventana. No se impone el escalado de viewport de la muestra V01 ni se afirma una cuadrícula estricta de pixel art en toda la ilustración del equipo.
- Nero conserva collider 12 × 24 y altura visual de referencia 24, con origen en los pies. Los cuerpos de salas y enemigos no se reescalan para acomodar arte.
- Atlas Nero: 1536 × 1728, celdas uniformes 192 × 192, ocho columnas y nueve filas. Cuerpo idle de 96 píxeles en atlas, mostrado a un cuarto de tamaño. Baseline 160.
- Atlas Ladrón/Vigía: 1024 × 640, celdas 128 × 128, ocho columnas y cinco filas. Baseline 112 y altura normalizada de cuerpo 72. Las alturas de personajes se configuran en presentation_catalog.json.
- Se extraen regiones transparentes de cada celda, se conserva su desplazamiento horizontal respecto al centro y se normaliza el apoyo inferior. El generador comprueba que cada fotograma cabe sin recorte en su celda. No se redibujan los originales ni se modifica el prototipo recibido.
- La estimación RGBA8 del atlas Nero baja de 162 MiB a 10,125 MiB sin mipmaps: una reducción de 16 veces en esa textura. Es una estimación por dimensiones, no una medición de VRAM o rendimiento total.

## Adaptación de las animaciones

| Estado V8 | Fuente/presentación |
|---|---|
| Reposo | Idle, bucle |
| Movimiento | Run; Walk se conserva en galería sin introducir una acción adicional |
| Salto / caída | Jump con avance de subida y pose de caída |
| Esquiva | Dash ajustado a la duración real de la esquiva existente |
| Ataque 1 / 2 | La misma fila Attack, con distinto comienzo de impacto y recuperación |
| Carga | Pose previa de Attack y luz existente; no hace daño antes de liberar |
| Daño | Damage abreviado como reacción gráfica; no bloquea controles por la duración del atlas |
| Muerte | Die; respawn mantiene su temporizador existente |
| Pulso | Pose Idle y onda tras activación válida del Eco |
| Curación | Pose Idle y anillo durante la curación real |
| Agacharse | Fila conservada para inspección, sin acción jugable añadida |

Pulso, curación y segundo golpe reutilizan poses con efectos y tiempos propios. No se presentan como tres nuevas animaciones corporales dibujadas a mano. La orientación se toma del actor y refleja únicamente el dibujo, con los volúmenes de daño V8 ya simétricos y comprobados.

## Recursos preparados para las etapas posteriores

| Etapa | Preparado ahora | Se comprobará al implementar la etapa |
|---|---|---|
| E07 | Familia Galerías y figura de Veya | Integración de sus encuentros y Ancla |
| E08 | Cinco filas de Vigía/Ladrón, escudo de Guardián y depósito de Devorador; variantes en galería | Defensa frontal, H1, drenaje y correspondencia de estados/tiempos reales |
| E09 | Componente boss_art: Mara con sondas en dos fases; Horizonte con núcleo y anillos; propiedades fase/aviso/daño/muerte | Patrones, ventanas de daño y claridad en una arena jugada |
| E10 | Tres composiciones ending_archivo/olvido/transformacion, sin textos ni elecciones | Texto, condiciones y selección desde el progreso existente |
| E11 | Theme con paneles, botones, foco y colores; HUD/pausa actuales adaptados | Flujos de menú, mapa, diario, opciones, controles y accesibilidad |

Las figuras de NPC son estáticas. Mara reutiliza su figura con movimiento de presentación, sondas y efectos; no hay una hoja corporal nueva de ocho cuadros por cada ataque. Horizonte usa piezas y efectos modulares. Son recursos y vistas previas para revisar, no jefes o finales funcionales. Hace falta verificar sincronización y acabado dentro de esos sistemas cuando existan. No es correcto declarar terminado todo el arte final del juego antes de esa revisión.

Para conectar los jefes: crear boss_art como hijo visual y suministrar identity, phase, warning, hurt, death_progress y moving desde la IA. Para otros enemigos, actor_art admite get_art_state() si el actor futuro ofrece ese método; en caso contrario usa el esquema de estados existente. El adaptador no debe mutar la IA. Configurar únicamente nombres de animación conocidos y probar los eventos reales.

El catálogo resources/presentation_catalog.json reúne alturas, asignación de familias, correspondencias y rutas de epílogos. No contiene una copia de salud, inventario, misiones ni requisitos de finales.

## Revisión manual

1. Ejecutar entregas/Ecos-ARTE-V02.exe, o abrir el proyecto y pulsar F5. Conserva el sistema de partidas actual. Para una sesión de revisión aislada se puede ejecutar con APPDATA apuntando a una carpeta de pruebas; las verificaciones automáticas ya lo hacen.
2. Revisar Nero: A/D, Espacio, Shift, clic corto, clic mantenido y liberado, Q al estar herido, E junto a un Eco y F en puntos interactivos. Esc pausa; C carga el checkpoint guardado. No esperar que R reinicie la campaña: esa función pertenece a las muestras antiguas.
3. Revisar suelo, bordes, piernas, dirección de golpes, anticipación de enemigos y avisos de caducidad. Probar daño, muerte, descanso y retorno. La pantalla debe seguir siendo legible con fondos y efectos activos.
4. Abrir scenes/art_review/galeria_equipo.tscn y pulsar F6; TAB cambia entre siete páginas. Alternativa: entregas/Ver-Galeria-ARTE-V02.cmd. Las vistas de menús son ejemplos de estilo y no botones funcionales.
5. Comunicar cambios de tamaño, contraste, animación o composición. Registrar revisor y fecha. No avanzar E07 hasta la revisión de las entregas que correspondan.

La captura general de las 18 salas está en docs/evidencias/ARTE_V02_18_salas.png. Las otras imágenes permiten comparar páginas de galería y salas individuales. Se inspeccionó el render, sin afirmar una partida manual completa, prueba física de mando ni rendimiento sostenido.

## Edición y reproducción

Los originales de ecos-prueba-1 permanecen en su carpeta. Los productos normalizados están en assets/game. PROCEDENCIA.md incluye los prompts y las fuentes complementarias; team_art_manifest.json registra hashes de 25 recursos del equipo y de las fuentes generadas.

Para regenerar atlas y objetos: ejecutar Godot --headless --path . -s tools/build_team_art.gd -- RUTA_ORIGINAL. Los dos archivos *_source_v01.png deben estar presentes. El generador hace preparación determinista de assets con Godot 4.7.2. Luego importar. Para regenerar epílogos, ejecutar epilogos_visuales.tscn con -- --ending-art-capture y volver a importar.

Para comprobar el conjunto: ./tools/verify_art_v02.ps1 -Export -Render. Guarda logs, prueba en perfil aislado, captura, exporta y ejecuta el smoke del mapa. Revisa errores de log además del código de salida.

Mantener celdas, baseline y nombres estables al reemplazar imágenes. No editar las dimensiones de collider para arreglar un dibujo ni actualizar dependencias durante esta integración. Guardar una v03 si se ensaya otra dirección; no sobreescribir las fuentes recibidas.
