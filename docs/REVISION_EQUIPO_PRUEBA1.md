# Revisión del prototipo del equipo — ecos-prueba-1

Fecha: 2026-10-24. Origen revisado: `C:/Users/ByMessias/Downloads/ecos-prueba-1`. Encargo: revisar lo que habían logrado los integrantes. No se modificó el original ni se integraron sus recursos en la campaña actual. No se considera aprobación de una etapa.

## Dictamen

Hay una base artística y un prototipo funcional que conviene aprovechar. Su presentación ya contiene personajes animados, decoración modular, fondos con profundidad y dos niveles montados. Recomiendo tomar este trabajo como candidato principal de identidad visual y revisar nuestra muestra ARTE-V01 a partir de él. Eso es una recomendación, no una aprobación estética dada por el usuario.

La integración debe conservar el trabajo visual y adaptarlo a las interfaces y reglas comprobadas del proyecto V8. Reemplazar toda la lógica actual por este prototipo introduciría diferencias de controles, escalas, combate y persistencia.

## Inventario comprobado

| Elemento | Qué hay |
|---|---|
| Proyecto | Godot 4.7; configuración Forward Plus y driver Windows D3D12 |
| Código | Cuatro scripts: jugador, enemigo común y dos zonas de transición |
| Escenas | Dos mundos, jugador y enemigo común: cuatro escenas en total |
| Escenarios jugables | Refugio de Ceniza y Galerías Hundidas |
| Nero | Nueve animaciones configuradas, ocho frames cada una: Idle, Walk, Run, Jump, Dash, Crouch, Attack, Damage, Die |
| Enemigo integrado | Vigía de Ceniza, cinco animaciones: Idle, Walk, Attack, Damage, Die |
| Otro enemigo gráfico | Hoja del Ladrón de Resonancia; no aparece integrado en las cuatro escenas |
| Recursos | 133 PNG, aproximadamente 76,17 MiB de archivos fuente; además dos vistas previas JPG |
| Mundos artísticos | Carpetas para ocho ambientes con fondos, capas, terreno y objetos; no equivalen a ocho niveles terminados |
| Control de versiones | No hay carpeta .git en la raíz recibida |

Se inspeccionaron visualmente la hoja completa de Nero, el Vigía, la vista previa de los ocho fondos y dos capturas reales de los escenarios. El estilo es detallado, con sombreado suave y grandes imágenes: todavía no constituye un pixel art de cuadrícula uniforme a 320 × 180.

## Qué funciona y qué se verificó

Se copió el proyecto, excluyendo `.godot`, a `.tools/review-ecos-prueba-1` dentro del proyecto actual. Esa copia se importó y ejecutó con Godot 4.7.2. No se ejecutó el motor contra la carpeta original.

La importación final no presentó errores de scripts. Un harness cargó ambos niveles y avanzó 60 pasos físicos en cada uno: Nero encontró suelo en ambos. Se consultaron los SpriteFrames en ejecución y se verificaron los nueve nombres de animación, cantidad de frames y parámetros de reproducción. También se midió la geometría de ataque y se simuló la acción dash con Nero en el aire.

Se capturaron ambos niveles mediante el render real de Godot, con salida correcta de guardado PNG. Para estas capturas se forzó Compatibility/OpenGL desde la línea de comandos, sin editar la configuración del prototipo. No se validó su renderer original Forward Plus/D3D12.

Capturas: `evidencias/EQUIPO_PRUEBA1_Refugio.png` y `evidencias/EQUIPO_PRUEBA1_Galerias.png`.

No se probó un recorrido manual completo, mando físico, combate completo contra enemigos, todas las transiciones, estabilidad prolongada ni rendimiento sostenido. No hay tests propios de este prototipo. La existencia de métodos no se presenta como prueba de todos sus resultados.

## Hallazgos prioritarios

### 1. El ataque del jugador no se refleja correctamente — confirmado geométricamente

En `Scripts/player.gd`, se mueve AreaAtaque a `42 * dirección`. Pero su CollisionShape2D tiene un desplazamiento adicional de aproximadamente +129 en X. El hijo no cambia de signo al voltear AnimatedSprite2D.

En el Refugio, el centro del volumen queda a +40,69 unidades del jugador al mirar a la izquierda y a +79,88 al mirar a la derecha; su semiancho es 60,93. Eso da aproximadamente [-20,23; 101,62] al mirar a la izquierda, frente a [18,95; 140,80] al mirar a la derecha. Existe algo de alcance izquierdo, pero la mayor parte del volumen sigue a la derecha. En Galerías se reproduce el mismo defecto con otra escala.

Recomendación: origen local del collider centrado dentro del área y reflejar toda la posición respecto al actor; probar con enemigos a ambos lados y paredes entre ellos. En la integración, usar el combate V8 y vincularle estos fotogramas, conservando su consulta de obstáculos.

### 2. Escala del jugador distinta entre niveles — confirmado

Refugio: escala global (0,466473; 0,491874). Galerías: (0,599045; 0,585500). Cambian el tamaño aparente, los colliders y la extensión del ataque. La escala tampoco es uniforme dentro de un mismo nivel. Además hay transformaciones fraccionarias anidadas en sprites, fondos y terreno.

Recomendación: fijar un tamaño de personaje en unidades del mundo y una resolución objetivo antes de integrar. Conservar el mismo collider y pivote en todos los niveles; adaptar el arte mediante un nodo visual separado. No trasladar las escalas del prototipo directamente a las 18 salas.

### 3. Dash y controles difieren de V8 — confirmado en ejecución y código

El dash se puede iniciar en el aire; el harness confirmó `AIR_DASH: true` en ambos niveles. No tiene condición de suelo ni recarga posterior en el script revisado. Dura 0,50 s a velocidad horizontal 700; otro dash puede comenzar tras terminar si se vuelve a pulsar.

Este prototipo asigna Q a dash, Shift a carrera y S a agacharse. El V8 actual usa Q para curar y Shift para esquivar en suelo. También hay carrera y agacharse que no forman parte del encargo actual.

Recomendación: recuperar los recursos gráficos de esos estados cuando sean útiles, manteniendo las acciones y restricciones V8. No incorporar mecánicas adicionales solo porque exista una animación.

### 4. Persistencia y recuperación incompletas — observado en código

Las zonas usan change_scene_to_packed/change_scene_to_file. Cada jugador nuevo inicializa vida máxima en _ready; no se encontró un estado compartido para salud, enemigos, puertas ni punto de retorno. Volver al exterior carga la posición inicial de esa escena. La muerte reproduce animación y bloquea control, pero no implementa reinicio/checkpoint. No hay tratamiento de caída fuera del nivel en el controlador.

Recomendación: integrar la presentación sobre el progreso y guardado ya existentes, con IDs y puntos de entrada estables. Estas conclusiones proceden de la inspección del código; no se ejecutó una partida completa de ida, vuelta y muerte.

### 5. Hoja de Nero sobredimensionada — medidas confirmadas

La hoja principal mide 6144 × 6912, con celdas de 768 × 768. Una textura RGBA8 de ese tamaño supone aproximadamente 162 MiB sin compresión ni mipmaps, antes de otras texturas y copias. Es una estimación del tamaño en memoria bajo ese formato, no una medición de VRAM durante el juego. El import revisado tiene compress/mode=0 y mipmaps desactivados.

Tiene transparencia real con valores intermedios. Los bordes inferiores no transparentes de Idle están entre 614 y 615 en la celda de 768: buena estabilidad aproximada en esa fila, con diferencia de un píxel. Esto no acredita alineación perfecta de las nueve animaciones ni transparencia libre de halos.

Recomendación: normalizar tamaño de salida, pies, márgenes y cuadrícula; reducir el lienzo vacío conservando pivotes y efectos. No reducir la hoja a ciegas: comparar calidad a la resolución final. El recurso Idle adicional mide 4096 × 512 y no es necesario importarlo además si se conserva el atlas completo para el mismo uso.

### 6. Enemigo y colisiones requieren adaptación — observado en código y escena

La IA tiene estados de patrulla, persecución, ataque, daño y muerte, con duración de animaciones y tiempo de impacto separado. Es una estructura útil para referencia. Pero el golpe comprueba distancia horizontal/vertical sin consulta de pared; puede dañar a través de obstáculos si los rangos coinciden. Su orientación se vuelve a calcular en el instante de impacto: revisar que la anticipación no engañe al jugador.

El código admite RayCast2D para paredes y bordes, pero la escena integrada no contiene esos nodos. No queda protección por esos rayos en la patrulla; no se probó una caída del enemigo en un borde.

Todos los cuerpos sin capas explícitas usan el valor por defecto, mientras V8 separa entorno, jugador y enemigos. No se deben copiar las máscaras sin adaptación.

El Vigía parece adecuado como candidato de aspecto para Guardián, pero esa correspondencia necesita aprobación. No añadir un cuarto enemigo ni cambiar su identidad automáticamente por el nombre del archivo.

### 7. Composición y capas — inspección visual

Refugio ya combina arquitectura, cápsula, objetos y suelo con una identidad clara. Galerías tiene atmósfera y profundidad, pero la captura muestra una franja gris superior y masas negras muy marcadas en la decoración central. Revisar cobertura de fondos, recortes y mezcla de capas antes de aceptar el acabado.

Las imágenes de terreno tienen un acabado de bloque grande, mientras la figura usa detalles más finos; el tamaño de píxel y la densidad visual necesitan unificación. Los fondos decorativos no deben confundirse con plataformas físicas.

Hay dos colecciones de fondos/capas, con documentación y estructuras diferentes. En las escenas se usa Fondos_Mundos_Asteria con dos Parallax2D; existe también un paquete de cuatro capas por ambiente. Elegir un conjunto canónico, verificar duplicados y evitar cargar ambos sin motivo. No se ha auditado la procedencia o licencia de todos los recursos.

## Propuesta de integración, pendiente de encargo

1. Elegir como referencia candidata el Nero y el Refugio de este equipo. Revisar si se desea este acabado detallado o una adaptación a cuadrícula más marcada. No mezclarlo automáticamente con la bufanda y paleta de ARTE-V01.
2. Resolver la resolución y escala: el proyecto actual tiene 320 × 180; este prototipo no fija ancho/alto lógico en project.godot y se capturó a 1152 × 648. Una posible resolución mayor es una decisión a medir, no un cambio aplicado.
3. Preparar un lote pequeño: Nero normalizado, fondo Refugio, suelo, una puerta y dos objetos. Conservar originales y registrar procedencia. No generar más arte equivalente antes de evaluarlos.
4. Integrar ese lote en una muestra independiente con controlador, combate, Eco y colisiones V8. Sin trasladar carrera, agacharse ni dash aéreo.
5. Aprobar visualmente una sala y verificar ataques a ambos lados, animaciones, pies, transparencias y lecturas de Eco. Después extender a S01–S06 con módulos reutilizables.
6. Aprovechar Galerías como segunda familia si encaja en el alcance; reservar el material de los otros seis ambientes como biblioteca, sin ampliar las tres familias y 18 salas acordadas.

## Evidencia y reproducción

En docs/evidencias se conservan EQUIPO_PRUEBA1_import.log, runtime.log, render.log, assets.log, dos capturas y los scripts harness/asset_audit. Los scripts se ejecutaron solo en la copia de revisión. El auditor de imágenes carga archivos fuente mediante Image.load_from_file: Godot avisa que esa vía no sirve al exportar. Es un aviso del instrumento de inspección, no un error de los sprites del equipo.

Comandos usados, con APPDATA aislado en `.tools/test-profile`:

```powershell
& 'C:/Program Files/Godot/Godot_v4.7.2-stable_win64.exe' --headless --path .tools/review-ecos-prueba-1 --import
& 'C:/Program Files/Godot/Godot_v4.7.2-stable_win64.exe' --headless --path .tools/review-ecos-prueba-1 --quit-after 600 -s res://review_harness.gd
& 'C:/Program Files/Godot/Godot_v4.7.2-stable_win64.exe' --path .tools/review-ecos-prueba-1 --rendering-method gl_compatibility --rendering-driver opengl3 --quit-after 600 -s res://review_harness.gd -- --review-capture
& 'C:/Program Files/Godot/Godot_v4.7.2-stable_win64.exe' --headless --path .tools/review-ecos-prueba-1 -s res://asset_audit.gd
```

Importación final, ejecución y render finalizaron con código 0; ninguna aserción de integración completa ni aprobación humana se deriva de ello. No hubo fusión, cambios de mecánicas, exportación nueva ni commit.
