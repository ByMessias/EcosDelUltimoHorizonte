# Procedencia — recursos de presentación V02

Actualización VIVO-V1, 2026-12-09: doce capas de parallax originales del mismo paquete del equipo, copiadas byte a byte. Origen relativo, destino y SHA256 en resources/living/parallax_manifest.json. Se usan las familias Refugio, Galerías y Ciudad Original (para Asteria); no equivalen a nuevas regiones. Se conservan sus alturas originales y una escala de anchura común. No se regeneran imágenes ni se modifican los originales. El registro histórico se conserva a continuación.

Fecha: 2026-10-25. Versiones normalizadas derivadas del paquete del equipo ecos-prueba-1. No se alteraron las fuentes de esa carpeta. El manifiesto resources/team_art_manifest.json registra 25 entradas de origen y sus SHA-256. Autoría/licencia de los recursos entregados por el equipo: pendiente de documentar por sus autores antes de distribución pública.

La normalización y el empaquetado se realizan con tools/build_team_art.gd y Godot 4.7.2: extracción de celdas, ajuste de escala y pivote de pies, recorte transparente, creación de atlas y reducción de fondos. No se trasladan scripts de movimiento ni combate del prototipo. No es una regeneración creativa de los fotogramas.

Las figuras de Orun, Lyra, Veya y Mara y las piezas de escudo/depósito son complementos nuevos creados con la herramienta integrada imagegen, sin API ni CLI de generación. La hoja Vigia_de_Ceniza_8x5.png del equipo se utilizó como referencia de estilo. Las figuras son estáticas y sus nombres no implican animación corporal completa. Se conservaron fuentes y transparencias; salidas normalizadas a 128 px de altura. El fondo de ARTE-V01 no es la dirección elegida para esta integración.

Fuentes generadas conservadas: npc_source_v01.png y equipment_source_v01.png. Se excluyen del ejecutable para no duplicar texturas de producción. Sus hashes quedan en el manifiesto.

Las tres imágenes ending_*.png se renderizan con Godot a partir de fondos, personajes y mecanismos de este paquete usando scripts/presentation/ending_art.gd. Son composiciones para revisión; no incluyen texto, condiciones, guardado ni elecciones del juego.

## Prompt de figuras

```text
Use case: stylized-concept. Asset type: supplemental static character sprites for a side-scrolling videogame. The provided images are STYLE REFERENCES ONLY: match the dark, detailed hand-painted pixel-inspired game art, weathered leather, aged bronze machinery and tiny cyan resonance highlights. Create one transparent RGBA sheet with FOUR DIFFERENT FULL BODY CHARACTERS, one each in four equal-width columns, one row, all feet on a common baseline, widely separated, no overlap, no floating debris. All characters in side/three-quarter side view facing RIGHT, standing still. Each character occupies only middle 60 percent of its column horizontally; retain clear empty gutters. Left to right: 1 ORUN elderly male mechanic, gray beard, weathered brown apron, compact tool bag, sturdy and clearly old. 2 LYRA adult female cartographer, short copper hair, green-gray explorer coat, rolled map and shoulder satchel. 3 VEYA adult woman echo manifestation, long blue-gray robe, pale softly translucent cyan edges, solemn, bodily silhouette remains readable. 4 MARA adult female scientist, dark burgundy long laboratory coat over bronze technical armor, hair tied back, one restrained cyan mechanical gauntlet. No weapons in attack, no effects beyond contained Veya edges. Consistent scale and material rendering, readable silhouette at small in-game size. Real transparent background, not black or checkerboard. No text, labels, UI, frame borders, logos or watermark. These are static visual candidates; not an animation sheet.
```

## Prompt de equipo

```text
Use case: stylized-concept. Asset type: two supplemental transparent equipment sprites for a dark detailed 2D side-scrolling game, matching the provided character artwork as STYLE REFERENCE ONLY. One sheet with TWO isolated objects, two equal-width columns, centered, generous empty transparent gutter between objects. Left column: a tall compact bronze and weathered steel SHIELD for an armored sentinel, shown from front with a slight three-quarter angle, heavy rim, worn rivets, dark textured metal, small inset cyan resonant diamond in center; strong shield silhouette, not a wheel or plain geometric disc. Right column: a compact cylindrical resonant RESERVOIR worn on a scavenger creature's back, aged bronze plates, two narrow glowing cyan glass tubes with fittings, short contained hose, mechanical clamps. No people, characters or environment. Match the detailed shaded pixel-inspired illustration of the reference, warm oxidized metal, dark crevices, restrained cyan highlights. Not flat vector art, no circles as placeholders. Objects do not overlap, fit fully within their own half, consistent detail and light from upper left. Genuine transparent background, no shadows outside the object, no text, labels, border, logo or watermark.
```

## Reproducción

Desde el proyecto, con Godot registrado: --headless --path . -s tools/build_team_art.gd -- RUTA_AL_PROYECTO_ORIGINAL. Después importar el proyecto. Para regenerar composiciones: ejecutar scenes/art_review/epilogos_visuales.tscn con -- --ending-art-capture; luego importar. Las capturas requieren render real. Los archivos fuente generados deben estar presentes para repetir la normalización.

