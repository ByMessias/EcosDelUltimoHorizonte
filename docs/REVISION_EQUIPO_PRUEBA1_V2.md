# Revisión del proyecto del equipo · 2026-12-08

Origen: `C:/Users/ByMessias/Downloads/ecos-prueba-1`. Encargo: analizar las novedades que dan más vida al juego, especialmente la intro. Esta revisión actualiza la observación histórica de octubre; no modifica ni integra el prototipo o la campaña V8. E15 y sus binarios se conservan.

## Dictamen

La aportación más valiosa es la puesta en escena: empezar con una incógnita, hacer que Nero responda, presentar el título después de su despertar y permitir que los habitantes reaccionen a los descubrimientos. Hay contenido concreto que conviene adaptar al juego actual. La versión V8 conserva una base más completa de campaña, guardado, finales y verificación; el prototipo ofrece una dirección útil para mejorar ritmo, presencia de personajes y recompensa de explorar.

Esto es una evaluación de Codex basada en código y ejecución preparada, no una aceptación artística del usuario ni una prueba humana de campaña completa. Las recomendaciones siguientes no son funciones ya incorporadas al RC1.

## Qué consta en la carpeta

| Elemento | Comprobado |
|---|---|
| Escenas activas | Siete TSCN: intro, dos mundos, jugador, enemigo común, robador y minijefe |
| Código | 22 scripts GDScript; cuatro autoloads: GameState, HUD, Dialogue y Mapa |
| Niveles montados | Refugio de Ceniza y Galerías Hundidas; no ocho regiones terminadas |
| Arte | 133 PNG y dos JPG; comparación contra la copia histórica: Assets sin cambios de contenido, excluyendo metadatos de importación |
| Nero | Nueve animaciones reales: Attack, Crouch, Damage, Dash, Die, Idle, Jump, Run, Walk |
| Sonido | No hay archivos de audio ni reproducción/síntesis de audio en los scripts y escenas revisados |
| Versión fuente | Carpeta sin Git; inventario con hashes en EQUIPO_V2_inventario.json |

Frente a la primera revisión, se añadieron 18 scripts GD y tres escenas activas. También hay archivos temporales de escenas; no cuentan como niveles nuevos. El arte existente se usa en más sistemas e interacciones.

## Aportaciones que funcionan

### Intro y despertar

Intro.tscn es ahora la escena principal. Se ejecuta esta secuencia: negro, pulsos rojos, respiración visual, «PROYECTO N-0.», «MEMORIA: VACÍA.», intervención textual de una persona desconocida, «Siglos después.» y carga del Refugio. Dentro del mundo aparece el intercambio Máquina/Nero: «RECUERDA.» / «No puedo.», seguido del título.

El paso de un prólogo abstracto al escenario convierte la amnesia en una situación visible y da un comienzo reconocible. Las pausas y el título crean ritmo. Se verificaron la transición al mundo y la bandera intro_done en ejecución. La suma de esperas y fundidos del prólogo es aproximadamente 20,5 segundos, además del tiempo de lectura; el despertar añade su diálogo y el título. No es una medición de duración humana de primera partida.

Los comentarios describen pitidos y una voz, pero _pulse solo cambia transparencia y color; la voz es texto. No se confunde una intención escrita con sonido terminado. Tampoco hay control para omitir el prólogo completo o una opción de efectos reducidos. Al volver a iniciar el proceso se pierde GameState: «una vez por partida» significa dentro de la sesión de memoria actual.

### Diálogo con presentación propia

Dialogue construye una caja inferior con nombre y color por hablante, texto a 45 caracteres por segundo, señal de avance y entrada para completar/pasar la frase. Detiene la simulación mientras se conversa. La captura de Lyra muestra texto legible a 1280×720 y deja ver el escenario detrás.

Nero responde, pregunta y expresa desconocimiento. Lyra y Orun tienen voces distinguibles. Esta interacción aporta más personalidad que una sucesión de mensajes informativos sin intercambio. Los NPC muestran un aviso de proximidad y admiten animación Idle si se les añade un AnimatedSprite2D. En los niveles recibidos, Lyra y Orun todavía son figuras geométricas provisionales; no tienen los retratos o cuerpos finales de nuestra campaña.

### Habitantes que recuerdan lo sucedido

Lyra tiene textos de primer encuentro, después del jefe, después de conseguir doble salto y repetición. En la prueba preparada entregó el mapa y activó has_map. Orun reconoce primer encuentro, registros y confesión; restaura barras, entrega tres fragmentos iniciales y abre el taller. Esas variantes hacen que regresar tenga un motivo narrativo.

Las variantes están escritas y parte de la interacción funciona, pero dos cadenas no pueden completarse como se espera con la configuración actual: los identificadores de registros y la bandera del jefe, detallados abajo.

### Recompensas visibles y taller

Los enemigos generan fragmentos con brillo y movimiento; el script de fragmento los atrae hacia Nero tras una breve espera. Las habilidades usan un objeto visible y un aviso de adquisición. El minijefe cambia de estado a mitad de vida, tiene barra propia y genera un objeto de doble salto al morir.

La estación de Orun ofrece dos líneas de mejora: Resonancia máxima (+25; costes 5/8/12) y vida máxima (+1; costes 10/18). La prueba del primer núcleo funcionó: con cinco fragmentos preparados, descontó cinco, elevó Resonancia de 100 a 125 y registró nivel 1. Los cinco fragmentos se inyectaron en el harness: esto comprueba una transacción, no la obtención legítima ni el equilibrio de la economía.

El taller convierte combatir y volver al refugio en una secuencia con propósito. Su balance usa cinco puntos de vida de base; no es equivalente a sumar uno a la escala de 100 PV de V8. Tampoco implementa mejoras de armas: sus compras son vida y energía. El banco sigue pospuesto en la versión actual hasta un nuevo encargo.

### Mapa y ambientación

Mapa distingue región actual, visitada, revelada y desconocida. Se obtiene mediante Lyra y abre con M. Muestra ocho regiones planeadas, pero solo dos tienen escenas. La revelación de una región no crea un nivel accesible.

Los fondos con parallax, la amplitud de escenario y los detalles arquitectónicos dan profundidad. Se conservan efectos de pulso en objetos, tintes de carga/impacto y avisos con desaparición gradual. No se encontraron partículas, iluminación dinámica o audio que deban atribuirse como nuevos sistemas de ambientación terminados.

## Correcciones observadas respecto a la revisión histórica

En ambos mundos Nero termina con escala global uniforme (0,55; 0,55): _ready impone body_scale, aunque los valores guardados en las escenas sigan siendo distintos. También se refleja el desplazamiento interno de la forma de ataque. El centro de ataque medido es +94,18 a la derecha y −94,18 a la izquierda en ambos mundos. Los defectos históricos de escala y de centro de ataque asimétrico no se presentan aquí como si siguieran sin corregir.

El dash tiene ahora recarga y limita su uso aéreo antes de aterrizar. Continúa siendo una regla diferente de la esquiva terrestre V8. La velocidad base 300 frente a 150 del juego actual no permite afirmar que la sensación sea exactamente el doble: cámaras, escalas y geometría de niveles también difieren.

## Problemas confirmados y límites

| Prioridad de revisión | Hallazgo y evidencia | Efecto / recomendación |
|---|---|---|
| Alta para la cadena de Orun | Los nodos orun_registro_1, _2 y _3 tienen todos flag_id=orun_registro_1; observado en las dos escenas instanciadas | Los tres no cuentan como descubrimientos únicos. Asignar identificadores y textos diferentes; probar recogerlos en distinto orden, morir y volver |
| Alta para la cadena de Lyra | Tras matar al minijefe en estado preparado, boss1_defeated sigue false. El jefe emite boss_defeated, pero no hay conexión que establezca esa bandera en las escenas recibidas | Lyra no activa su rama posterior al jefe. Conectar una resolución de progreso persistente y probar el regreso. Sí apareció el objeto de habilidad: recompensa y bandera son hechos distintos |
| Alta para el mecanismo EcoPuerta | Al entrar al Refugio: ERROR «EcoObjeto necesita un CollisionShape2D como hijo». El nodo no tiene esa colisión y usa inverted=false | No funciona como puerta sólida que abre al alimentar. Configurar colisión y modo; comprobar cierre con actor dentro antes de usarlo como acceso obligatorio |
| Alta antes de adoptar su progreso como campaña | GameState mantiene datos en variables; no hay escritura/lectura de guardado en los scripts revisados | Compras, registros y habilidades sobreviven a cambios de escena o respawn dentro del proceso, pero no hay persistencia de campaña en disco. Adaptar a nuestro guardado validado |
| Media de presentación | Once nombres de animación solicitados por código no existen en SpriteFrames | Attack2/3, AttackUp/Down y Heavy reutilizan Attack; Charge, Heal, Parry, Special y Overdrive no tienen animación corporal propia; Fall tiene alternativa a Jump. Una función no demuestra una animación nueva |
| Pendiente narrativo | El prólogo dice «Siglos después» y Orun afirma haber reparado las cámaras de las que salió Nero | Explicar su longevidad, identidad o fuente del recuerdo; no inventar una solución ni asumir contradicción resuelta |
| Pendiente de experiencia | No hay omisión completa de intro; la pausa se activa/desactiva directamente desde varios sistemas | Añadir omisión clara y compatible con mando, persistir su reproducción y coordinar diálogo/taller/mapa para evitar desbloqueos de pausa ajenos |

Se comprobó una sospecha de teclas duplicadas: Q corresponde a dash y **no** al Eco en la configuración recibida. Eco ya está asignado a E en project.godot; el KEY_Q del método _ensure_actions no lo sobrescribe. No se registra una colisión inexistente por leer solo ese valor de respaldo. Interacción E, curación H, mapa M y otros controles aún difieren de V8 y deben adaptarse si se integra contenido.

El Eco materializa colisión sin consulta de ocupación y el diálogo no encola llamadas simultáneas: si active ya es true, una nueva llamada retorna. Son riesgos observados en código, no fallos de ocupación o concurrencia reproducidos en esta sesión. Antes de integrar, deben probarse y resolverse con las políticas ya existentes en V8.

## Recomendación para el juego actual

1. **Adaptar prólogo y despertar.** Flujo propuesto: menú actual → Nueva partida → prólogo breve omisible → despertar en S01 → primer objetivo. Continuar debe cargar el checkpoint y no repetir la intro. Decidir cuánto anticipar N-0 y cómo casar al Nero recién despertado con el texto actual que lo presenta como recolector. Reutilizar el audio actual donde corresponda y añadir los sonidos necesarios de forma explícita.
2. **Adoptar la presentación de conversaciones y el intercambio con Nero.** Usar los identificadores, controles reasignables y guardado existentes. Convertir textos a datos editables y conservar subtítulos completos, avance de texto y opciones de lectura. No sustituir automáticamente todo el sistema por autoloads nuevos.
3. **Añadir variantes de retorno según progreso real.** Conectar Lyra y Orun con las misiones V8 y recompensas ya persistentes; adaptar registros y destino de las pistas a las 18 salas. Evitar que el diálogo prometa Ciudad Sumergida u otras regiones no incluidas en esta edición.
4. **Pulir respuestas visuales y ambientales.** Jerarquía de avisos, entradas/salidas suaves, reacciones del personaje y objetos; señales legibles con efectos reducidos. Mantener el arte de NPC ya integrado y comprobar cada animación corporal disponible antes de anunciarla.
5. **Revisar el taller como ampliación separada.** Su concepto encaja con la petición anterior del usuario, pero importar su moneda, compras o estadísticas modifica balance, guardado y alcance. Partir de la propuesta de banco existente y definir un único diseño antes de programar. No introducir doble salto, reflejo, rebotes, ocho regiones o poderes extra por encontrarse en este prototipo.

Estas prioridades son recomendaciones de esta revisión, no una nueva etapa aprobada ni trabajo ya integrado. Primero conviene preparar una muestra de prólogo y conversación en S01 y revisarla; el progreso, la geometría y los finales actuales pueden conservarse.

## Qué se ejecutó y cómo reproducirlo

Se copiaron 331 archivos no pertenecientes a .godot/.git a `.tools/review_equipo_20261208`, conservando UID y recursos. Se importó con Godot 4.7.2 y se ejecutó un harness gráfico en esa copia, con APPDATA aislado. Se forzó Compatibility/OpenGL a 1280×720; **no se validó el Forward Plus/D3D12 original**.

Importación: salida cero y sin errores encontrados. Ejecución: la secuencia de análisis terminó, pero hubo el error de EcoPuerta; el marcador EQUIPO_V2_REVIEW: PASS solo indica que terminó el harness, no que el prototipo esté libre de errores. No se rebaja ni oculta ese fallo.

Se recorrió la intro mediante entradas sintéticas de avance, se capturaron texto/título/escenarios, se abrió el diálogo de Lyra y el mapa, se abrió la tienda de Orun y se probó una compra preparada. Después se cargó Galerías y se mató al minijefe por una llamada de prueba para comprobar bandera y recompensa. Tras la intro se desactivó la física de los actores para preparar las vistas; no se simula una partida humana ni se atribuye victoria legítima. La captura de Galerías puede conservar un aviso anterior porque el harness cambia de escena directamente.

Evidencia: EQUIPO_V2_runtime.json, EQUIPO_V2_bindings.json, EQUIPO_V2_ejecucion.log y nueve capturas EQUIPO_V2_*.png. Harness reproducibles conservados como EQUIPO_V2_probe.gd.txt y EQUIPO_V2_bindings.gd.txt; copiarlos como GD a una copia importada para repetir. Comandos: Godot --headless --rendering-method gl_compatibility --path COPIA --import; Godot --path COPIA --rendering-method gl_compatibility --resolution 1280x720 -s review_probe.gd. La sonda de controles usa -s review_bindings.gd en headless. El destino de evidencias del harness supone la copia bajo .tools de este repositorio.

No se ejecutaron pruebas físicas de mando, recorrido manual completo, pruebas prolongadas de combate, equilibrio de economía, rendimiento comparativo, exportación o recuperación de un guardado del prototipo entre procesos. Se revisaron visualmente las capturas de terminal, despertar, título, Lyra, mapa, taller y Galerías. No se afirmó escuchar audio inexistente.

Al terminar se verificó que los archivos originales inventariados mantienen sus hashes y que scripts, escenas, recursos y binarios de EcosDelUltimoHorizonte no cambiaron. Solo se añaden informe y evidencias de análisis. No se publica nada ni se cierra una revisión del equipo en su nombre.
