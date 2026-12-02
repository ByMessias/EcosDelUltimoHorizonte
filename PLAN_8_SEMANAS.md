# Plan de desarrollo de Ecos del Último Horizonte

## Tres integrantes y ocho semanas con Codex

Investigación realizada el 21 de octubre de 2026. Disponibilidad confirmada: 20 horas semanales por integrante y experiencia inicial. Capacidad total: 3 × 20 × 8 = 480 horas humanas. Las horas de generación de Codex no se cuentan como personas adicionales ni garantizan un multiplicador fijo de productividad.

La recomendación es producir una edición breve y completa de 18 salas, con inicio, progreso, dos jefes, un minijefe y tres finales. Las 72 salas del diseño integral quedan como visión de expansión. Esta reducción es una propuesta de producción que debe confirmarse en E00; el documento original se conserva como referencia y no se ha sobrescrito.

El resultado de estas ocho semanas sería un juego corto para Windows, con duración objetivo de 60 a 90 minutos en primera partida, sujeto a pruebas. No equivale a completar las ocho regiones y todas las habilidades del diseño de largo plazo. Mantener las 72 salas exigiría revisar plazo, experiencia, recursos o nivel de acabado; no hay evidencia para prometer ese alcance en 480 horas iniciales.

## 1 Resultado comprometido y límites

### Edición propuesta para las ocho semanas

| Elemento | Compromiso propuesto |
|---|---|
| Plataforma | Windows de 64 bits, teclado y mando |
| Presentación | Pixel art sencillo, coherente y legible; 320 × 180 como base |
| Mundo | 18 salas, 3 sectores, 6 checkpoints y 3 atajos |
| Protagonista | Nero con movimiento, salto, esquiva, ataque y curación |
| Ecos | Activación temporal y Ancla; terminales obligatorios alimentados |
| Mejoras de acceso | Golpe de Ruptura y Ancla Temporal |
| Enemigos | Acechador, Guardián y Devorador |
| Encuentros mayores | Centinela, Mara y Horizonte |
| Narrativa | Nero, Lyra, Orun, Veya y Mara; tres encargos breves |
| Finales | Archivo, Olvido y Transformación, con ilustraciones o composiciones estáticas y texto |
| Persistencia | Una campaña con autoguardado, copia de recuperación y registro de finales |
| Interfaz | Menú, pausa, vida, Resonancia, mapa de salas y diario breve |
| Accesibilidad | Reasignación, volumen, subtítulos, reducción de destellos y una asistencia de daño |
| Entrega | Ejecutable, fuentes, instrucciones, créditos, licencias y registro de pruebas |

Se posponen doble salto, Dash Resonante, Reflejo, Eco Inverso, Resonancia Máxima, Forma Resonante, tiendas, moneda, viaje rápido, variantes enemigas, doblaje, cinemáticas complejas, multijugador y otras plataformas. La esquiva básica permanece. Hacer menos sistemas reduce también sus combinaciones de errores.

Los seis diseños de enemigos ya generados siguen siendo referencias. Solo se adaptan tres a sprites jugables durante este ciclo. Las ilustraciones grandes no son animaciones terminadas ni sustituyen la revisión a resolución real.

### Reserva de tiempo

En las semanas 1 a 6 se asignan, como referencia, 45 horas de construcción y 15 de aprendizaje, integración y revisión por semana. Las semanas 7 y 8 se destinan a probar, corregir, terminar presentación y entregar. Resultado: 270 horas de construcción planificada y 210 de aprendizaje, revisión, correcciones y cierre. Son presupuestos de planificación, no estimaciones garantizadas por función.

## 2 Herramientas investigadas y elección

### Conjunto recomendado

| Herramienta | Uso en el equipo | Decisión |
|---|---|---|
| Godot estándar 4.7.2 | Motor y exportación Windows | Candidato inicial; mismo binario y plantillas para todos |
| GDScript | Lógica del juego y pruebas | Evita incorporar C# y un SDK adicional |
| Codex | Editar, implementar, ejecutar comprobaciones y corregir | Un encargo pequeño por vez; revisión humana antes de avanzar |
| Coding-Solo Godot MCP | Operaciones de proyecto, escenas, ejecución y errores | Puente inicial a validar en E01; alternativa operativa por archivos y línea de comandos |
| Node.js LTS | Ejecutar el puente MCP | Estandarizar una versión LTS exacta después de la prueba |
| Git y repositorio privado GitHub | Historial, integración y copia remota | Una rama principal que siempre abra y ejecute |
| GitHub Issues y Projects | Tareas, fallos y etapas | Un único tablero, sin añadir otra aplicación de gestión |
| GUT 9.7.1 | Pruebas GDScript | Candidato compatible con Godot 4.7.x según su tabla; validar localmente |
| Pixelorama | Limpiar y animar sprites | Herramienta base de arte; no instalar varios editores equivalentes |
| Audacity | Recortar, normalizar y preparar sonidos | Herramienta base de audio |
| itch.io | Entrega privada de pruebas y eventual publicación | Preparar al final; publicación requiere decisión del equipo |

La descarga oficial muestra Godot 4.7.2 y plantillas de exportación. Para este 2D recomiendo empezar con Compatibility, elección apoyada por la orientación del motor hacia proyectos 2D y equipos modestos. La combinación completa todavía debe pasar E01. [Descarga de Godot](https://godotengine.org/download/windows/), [renderizadores](https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html).

GUT publica una correspondencia 9.7.1 → Godot 4.7.x. Encontré encabezados antiguos en su documentación enlazada, por lo que se debe fijar el paquete real y demostrar una prueba que pasa y otra que falla antes de confiar en la integración. [Tabla de versiones de GUT](https://github.com/bitwes/Gut).

Pixelorama permite animación por fotogramas y exportación de spritesheets; Audacity cubre edición y conversión de audio. GitHub Projects puede reunir tareas e incidencias del repositorio. No hace falta usar todos sus automatismos para tres personas. [Pixelorama](https://pixelorama.org/), [Audacity](https://www.audacityteam.org/), [GitHub Projects](https://docs.github.com/en/issues/planning-and-tracking-with-projects/learning-about-projects/about-projects).

### Qué permite realmente conectar Codex y Godot

Codex admite servidores MCP configurados mediante comandos o configuración TOML, incluida configuración de proyecto de confianza. Esto permite exponer operaciones del motor como herramientas. No significa que cualquier enlace a Godot conceda automáticamente control visual completo. [Documentación oficial de MCP](https://learn.chatgpt.com/docs/extend/mcp?surface=cli).

El puente Coding-Solo documenta lanzamiento del editor, ejecución y detención, lectura de salida, consulta de versión y operaciones sobre escenas y nodos. Lo recomiendo como primera opción por cubrir el ciclo necesario. No atribuyo a este puente captura de pantalla, simulación de mando o evaluación automática de si el combate resulta divertido. Esas capacidades necesitan comprobarse por separado o implementarse como pruebas del proyecto. [Repositorio Coding-Solo](https://github.com/Coding-Solo/godot-mcp).

La vía de respaldo es importante: Codex puede modificar archivos del proyecto y llamar al ejecutable de Godot para importar, ejecutar scripts y exportar. Un fallo del puente no debe detener el calendario. [Línea de comandos de Godot](https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html).

### Otros puentes evaluados

| Opción | Lo que declara su fuente | Uso recomendado |
|---|---|---|
| Coding-Solo | Ejecución, salida de errores y edición de escenas mediante herramientas | Primera prueba del equipo |
| AkiraZ1 | Puente dentro del editor y servidor Node; declara pruebas en Godot 4.7 | Alternativa si necesitáis específicamente editar el estado del editor abierto; exige otra prueba local |
| Funplay | Plugin de editor, inspección y puente de ejecución | No usar como dependencia inicial: la ficha consultada marca esa versión como inestable |

Las tres son integraciones de terceros, no una conexión oficial desarrollada por OpenAI y Godot conjuntamente. [AkiraZ1](https://github.com/AkiraZ1/godot-mcp), [ficha de Funplay](https://store.godotengine.org/asset/funplay/funplay-godot-mcp/).

No recomiendo instalar los tres puentes a la vez. Dificultaría saber qué herramienta controla qué proyecto. La búsqueda en el directorio de plugins disponible en esta sesión no devolvió Godot; eso no impide configurar un MCP local ni demuestra que no existan otras integraciones.

### Estado comprobado en esta sesión

Se detectaron Git 2.53.0.windows.3, Node 22.14.0 y Codex CLI 0.163.0-alpha.11. No apareció Godot entre los comandos disponibles; puede existir como ejecutable portátil fuera de PATH. No se instaló Godot, no se conectó un MCP y no se ejecutó todavía un proyecto del juego.

Para el equipo propongo Node 24 LTS, fijando el parche concreto al preparar E01; la página oficial consultada lo identifica como LTS. No se debe instalar Node 18 solo porque sea el mínimo histórico de un puente. [Versiones de Node.js](https://nodejs.org/en/about/previous-releases).

## 3 Reparto de responsabilidades

Los nombres A, B y C son roles para asignar a las tres personas. Cada una dispone de 20 horas por semana. Codex es el ejecutor asistido de tareas; la responsabilidad de aceptar el resultado sigue siendo humana.

| Persona | Responsabilidad principal | Revisión que realiza |
|---|---|---|
| A | Integración técnica, Godot, código, guardado, conexión MCP y exportación | Verifica errores, pruebas, cambios y ejecutables |
| B | Diseño jugable, salas, narrativa, objetivos y criterios de aceptación | Juega las tareas técnicas y comprueba comprensión y continuidad |
| C | Arte, animación, interfaz, sonido y registro de fallos | Comprueba legibilidad, coherencia visual y problemas de uso |

Nadie necesita conocer todo desde el primer día, pero A debe poder explicar cómo arrancar, leer un error y recuperar una versión; B debe poder probar una sala y describir un fallo reproducible; C debe poder exportar un sprite y verificarlo en el motor. El aprendizaje forma parte del presupuesto semanal.

### Cómo evitar que tres personas y Codex se estorben

Una persona integra cambios en la rama principal. Cada tarea utiliza una rama corta. Solo un editor y un agente escriben en una misma copia del proyecto al mismo tiempo. B y C trabajan en sus copias y entregan archivos o cambios delimitados.

Si los tres usan Codex, cada sesión debe apuntar a su propia copia del repositorio y tener un encargo distinto. Una conexión MCP al editor abierto puede ignorar la rama que se pretendía editar si se configuró mal: antes de una operación debe confirmarse la ruta real de ese editor. Con un puente de puerto fijo, no abrir varias instancias conectadas al mismo puerto.

Durante la primera semana, A concentra la automatización del motor y las integraciones. B prepara salas y pruebas; C prepara recursos y valida su importación. No se necesita una red de agentes autónomos para empezar.

## 4 Calendario de ocho semanas

Las semanas son relativas al inicio efectivo. No se han supuesto fechas de comienzo ni disponibilidad en fines de semana. El equipo realiza cinco jornadas de aproximadamente cuatro horas por persona cada semana.

| Semana | Etapas | Entrega del viernes | Revisión obligatoria |
|---|---|---|---|
| 1 | E00 alcance, E01 herramientas, E02 Nero | Proyecto exportable y sala de movimiento | Los tres ejecutan la misma versión; copia recuperable |
| 2 | E03 Ecos, E04 combate y persistencia | Bucle de jugar, morir, guardar y continuar | Energía cero, plataformas ocupadas, daño y recarga |
| 3 | E05 fragmento terminado, E06 mapa completo provisional | Primer sector representativo y 18 salas conectadas | Una persona externa entiende el núcleo; accesos coherentes |
| 4 | E07 segundo sector, E08 recursos y enemigos | Dos sectores jugables y tres enemigos | Retornos, H1/H3 y lectura de ataques |
| 5 | E09 desenlace jugable, E10 misiones y finales | Campaña completa de principio a fin | Tres finales alcanzables con requisitos correctos |
| 6 | E11 presentación, E12 cierre de contenido | Versión alfa completa, sin funciones nuevas pendientes | Arte, audio, interfaz y guardado integrados |
| 7 | E13 pruebas externas y corrección | Versión beta con bloqueos resueltos | Partidas nuevas y cargadas; teclado y mando |
| 8 | E14 candidato final, E15 entrega | Versión final empaquetada y fuentes reproducibles | Instalación limpia, créditos, licencias y revisión conjunta |

### Presupuesto de cada etapa

Son horas humanas de equipo, incluidas revisión y aprendizaje; no son duración de una llamada a Codex. Las tres columnas suman 20 horas por persona en cada semana.

| Etapa | Semana | A | B | C | Total |
|---|---:|---:|---:|---:|---:|
| E00 | 1 | 4 | 3 | 3 | 10 |
| E01 | 1 | 8 | 6 | 6 | 20 |
| E02 | 1 | 8 | 11 | 11 | 30 |
| E03 | 2 | 10 | 8 | 6 | 24 |
| E04 | 2 | 10 | 12 | 14 | 36 |
| E05 | 3 | 12 | 10 | 8 | 30 |
| E06 | 3 | 8 | 10 | 12 | 30 |
| E07 | 4 | 10 | 6 | 14 | 30 |
| E08 | 4 | 10 | 14 | 6 | 30 |
| E09 | 5 | 14 | 12 | 10 | 36 |
| E10 | 5 | 6 | 8 | 10 | 24 |
| E11 | 6 | 12 | 10 | 8 | 30 |
| E12 | 6 | 8 | 10 | 12 | 30 |
| E13 | 7 | 20 | 20 | 20 | 60 |
| E14 | 8 | 12 | 12 | 12 | 36 |
| E15 | 8 | 8 | 8 | 8 | 24 |
| Total | 8 semanas | 160 | 160 | 160 | 480 |

No se deben consumir las semanas 7 y 8 para seguir añadiendo regiones. Si una etapa se retrasa, se aplica el recorte previsto o se revisa la fecha; no se declara terminada sin cumplir su aceptación.

## 5 Qué debe hacerse en cada etapa

### E00 Confirmar el producto

Confirmar las 18 salas y las exclusiones, asignar A/B/C y registrar la disponibilidad. Codex prepara el estado del proyecto y las tareas. B verifica que la adaptación conserva la historia; C calcula la carga básica de arte; A comprueba que el alcance tiene sistemas implementables.

Salida: alcance V8 aprobado y prioridades inequívocas. Si se exige mantener las 72 salas, esta etapa devuelve una revisión de plazo y no finge que cabe en el calendario.

### E01 Preparar herramientas y probar la conexión

Instalar o localizar las herramientas, fijar versiones, crear el proyecto y comprobar el puente en una escena desechable. Codex debe consultar versión y proyecto, crear un nodo de prueba, guardar, ejecutar, recuperar un error intencional y detener la ejecución. A verifica el resultado dentro de Godot. Configurar Git y exportar una escena mínima.

Salida: informe de versiones y herramientas realmente probadas. Si MCP consume más de cuatro horas de diagnóstico sin funcionar, continuar mediante archivos y ejecutable de Godot; registrar el bloqueo del puente por separado.

### E02 Construir Nero y la cámara

Implementar movimiento, salto, esquiva, colisión y cámara con gráficos provisionales. B diseña una sala con escalones y huecos; C establece escala, paleta y un sprite de referencia. Codex separa datos de movimiento y lógica para facilitar ajustes.

Salida: recorrido estable con teclado y mando, sin quedar atrapado en bordes. No se añade doble salto ni animación final de todas las acciones.

### E03 Implementar el Eco básico

Crear plataforma temporal, objetivo visible, terminal alimentado, temporizador, advertencia de caducidad y política de ocupación. Comprobar pausa, salida de sala y energía cero.

Salida: el jugador predice qué aparecerá y cuándo termina; no se materializa un sólido dentro de Nero ni se cobra una activación fallida.

### E04 Completar combate y persistencia mínima

Implementar daño, esquiva, ataque, curación, Resonancia, Acechador, muerte, checkpoint y guardado inicial. Dividir esta etapa en subtareas separadas; no solicitarlo como una única modificación enorme.

Salida: jugar, morir, reiniciar y cargar conserva los objetos únicos sin duplicarlos. Las pruebas de daño y guardado pasan y una revisión manual confirma la respuesta del combate.

### E05 Terminar el primer fragmento representativo

Completar las seis salas iniciales con Centinela y Ruptura, una conversación, un atajo y arte de referencia. Codex entrega una exportación numerada; B y una persona ajena al desarrollo la juegan sin instrucciones verbales.

Salida: primera experiencia de unos 10 a 15 minutos, duración orientativa, que demuestra la identidad del juego. Si no se entiende el Eco o el movimiento sigue fallando, se corrige antes de ampliar.

### E06 Construir el recorrido completo provisional

Crear las otras doce salas con geometría simple, conexiones, seis checkpoints y bloqueos declarados. Incluir sustitutos temporales claramente marcados de jefes y diálogos. B inspecciona el mapa completo; A valida escenas e identificadores; C limita los módulos visuales necesarios.

Salida: existe ruta provisional de inicio a final. Esta salida no significa que los jefes, misiones y final estén terminados.

### E07 Completar el segundo sector

Implementar Ancla, los encuentros de Veya, el encargo de Lyra y las salas S07 a S12. Codex reutiliza componentes de Echo y puertas existentes. B comprueba regreso con H1 y H3; C termina el segundo conjunto visual y sus señales.

Salida: el segundo sector funciona y el jugador puede volver para terminar tareas. Ningún recorrido obligatorio depende de una reserva personal consumible.

### E08 Integrar los tres enemigos y recursos reutilizables

Añadir Guardián y Devorador y terminar la adaptación de sus sprites junto al Acechador. C entrega fotogramas alineados y documentados; Codex configura animaciones e impactos; B prueba combinaciones de dos enemigos.

Salida: se distinguen las señales, el blindaje y el drenaje. No se incorporan Espectro, Repetidor o Fragmentado por estar disponibles como conceptos.

### E09 Hacer jugable el desenlace

Completar S13 a S18, Mara y Horizonte con dos fases y repertorios pequeños. Los cambios de arena usan mecanismos ya probados. Codex implementa el acceso al cierre sin resolver la elección durante un ataque.

Salida: se puede terminar la campaña con los dos procedimientos básicos. Los jefes no requieren habilidades pospuestas.

### E10 Cerrar misiones y tres finales

Implementar tres encargos breves, la prueba de descarga y las condiciones de Transformación. Usar texto y composiciones estáticas para los epílogos. Las opciones y sus costes deben ser comprensibles.

Salida: pruebas con y sin requisitos, los tres finales y la carga anterior al jefe funcionan. Las consecuencias conservan la lógica de la historia.

### E11 Terminar interfaz audio y accesibilidad

Cerrar menú, pausa, mapa, diario, controles, volumen y asistencia. Integrar audio autorizado y exportaciones de arte. Codex configura recursos y opciones; C revisa legibilidad; B prueba sin conocer los controles previamente.

Salida: una persona puede empezar, consultar su objetivo, ajustar el juego y continuar una partida sin ayuda.

### E12 Congelar contenido

Revisar las 18 salas, todas las recompensas y textos. Sustituir los recursos provisionales todavía visibles o simplificar formalmente el contenido. Registrar los requisitos del equipo mínimo de prueba y producir la alfa completa.

Salida: todo el contenido comprometido existe; lo pendiente son errores o ajustes, no sistemas enteros. A partir de aquí no se amplía el catálogo.

### E13 Probar con personas externas y corregir

Tres a cinco participantes nuevos, si se dispone de ellos, juegan la versión exportada. B observa comprensión; C registra vídeo y evidencia con consentimiento; A y Codex corrigen problemas priorizados. Si no hay participantes externos, intercambiar recorridos entre integrantes, reconociendo que esa evidencia es menos independiente.

Salida: ningún fallo crítico de progreso o guardado conocido; las incidencias restantes tienen gravedad, reproducción y decisión explícita.

### E14 Validar el candidato final

Hacer partidas nuevas y cargadas, verificar los tres desenlaces y exportar desde una copia limpia. Probar en al menos dos equipos si están disponibles. Medir rendimiento en las salas de mayor carga, sin prometer 60 FPS solo por tratarse de pixel art.

Salida: candidato de entrega identificado por versión y commit; ningún cambio posterior entra sin repetir las comprobaciones afectadas.

### E15 Empaquetar y entregar

Preparar ejecutable, archivos necesarios, fuentes, instrucciones, créditos, licencias y problemas conocidos menores. A valida instalación; B confirma contenido; C revisa presentación. Codex prepara un borrador de página de distribución y la lista de archivos, sin publicar automáticamente.

Salida: el equipo puede reconstruir el juego, otra persona puede abrirlo y el responsable decide su distribución. Publicar, comprar servicios o cambiar cuentas no forma parte de una autorización implícita del agente.

## 6 Ciclo de trabajo con Codex

Cada etapa se divide en encargos que idealmente quepan en una sesión de una a tres horas incluyendo revisión. Si excede ese tamaño, se divide antes de empezar. La ficha incluye objetivo, archivos o sistemas permitidos, dependencias, pruebas y resultado visible.

El ciclo es: tarea preparada → Codex lee el estado y propone brevemente la modificación → implementa → ejecuta comprobaciones → corrige fallos → entrega evidencia → persona revisora juega o inspecciona → se aprueba y registra → se toma la siguiente tarea.

Codex debe corregir por sí mismo errores dentro del encargo, sin pedir permiso para cada ajuste reversible. Debe detenerse antes de iniciar otra etapa cuando la actual necesita revisión humana, como pide este flujo de trabajo. Una prueba no ejecutada se informa como no ejecutada, no como correcta.

AGENTS.md contiene instrucciones permanentes reconocidas por Codex. El paquete incluye una plantilla breve que remite al alcance, estado y tareas; el documento largo no se pega entero en ese archivo. [Instrucciones AGENTS.md](https://learn.chatgpt.com/docs/agent-configuration/agents-md).

### Informe obligatorio de entrega

- Qué cambió y qué requisito resuelve.
- Archivos modificados y alcance respetado.
- Pruebas ejecutadas, resultado y registro.
- Cómo comprobarlo manualmente en menos de cinco minutos.
- Errores conocidos o decisiones pendientes.
- Versión o commit y estado «pendiente de revisión humana».

### Tablero y reunión diaria

Columnas: Pendiente, Preparada, En curso, Revisión humana, Aceptada y Bloqueada. Máximo una tarea de código en curso por copia de proyecto y dos tareas en revisión por equipo. Aceptada requiere nombre de revisor y evidencia.

En diez minutos al inicio de cada jornada: qué quedó probado, qué está bloqueado y qué se entregará hoy. Al terminar: actualizar el estado y dejar una versión ejecutable cuando cambió algo jugable. No se acumulan cinco días de código sin abrir el juego.

## 7 Pruebas que no se deben omitir

Las pruebas automáticas cubren daño, consumo, temporizadores, objetos únicos, guardado y requisitos de final. Las manuales cubren respuesta, claridad, dificultad, cámara, accesibilidad y calidad visual. Importar sin errores no demuestra que la partida pueda completarse.

En cada semana debe existir un ejecutable probado. Los registros de pruebas incluyen la versión exacta, caso, resultado, pasos y captura o log cuando aporta evidencia. Probar un archivo modificado sin abrir la escena que lo usa es insuficiente para cambios de juego.

Un fallo crítico es pérdida de guardado, cierre inesperado o bloqueo de avance obligatorio. Debe resolverse antes de ampliar la etapa afectada. Un error visual menor puede registrarse, siempre que no oculte señales ni impida leer.

## 8 Reglas de recorte

| Momento | Señal de retraso | Respuesta concreta |
|---|---|---|
| Final de semana 1 | Conexión MCP aún inestable | Usar archivos y ejecutable; mantener la prueba del puente fuera de la ruta crítica |
| Final de semana 2 | Bucle jugar y guardar incompleto | Simplificar ataques y eliminar un enemigo previsto antes de añadir salas |
| Final de semana 3 | Primer sector no comprensible | Reducir campaña a 12 salas conservando los tres sectores y las escenas esenciales |
| Final de semana 5 | No hay partida completa | Reducir patrones y encargos, sin eliminar silenciosamente finales comprometidos |
| Final de semana 6 | Persisten funciones enteras sin implementar | Renegociar entrega como versión de prueba o ampliar plazo; no llamar final a una alfa |

Todo recorte actualiza el alcance y sus pruebas antes de cambiar código. No se recortan guardado, recuperación, controles básicos ni el sentido del desenlace. Si se mantiene la exigencia de todo el diseño original, debe cambiar otra restricción.

## 9 Primeros dos días

Día 1: asignar roles, confirmar alcance, abrir el paquete en la carpeta del nuevo proyecto, realizar E00, localizar Godot y comprobar el entorno. A dirige instalación e historial; B lee las 18 salas y prepara criterios; C fija escala y simplificación de Nero y Acechador.

Día 2: terminar la prueba de conexión, importar una escena, producir un ejecutable mínimo y restaurar desde otra copia. Después empezar E02. No comenzar por los jefes o por producir todas las ilustraciones.

El paquete adjunto contiene el alcance reducido, las fichas de las 16 etapas con mensajes para Codex, instrucciones permanentes, configuración documentada, pruebas, estado inicial y referencias. Los archivos del proyecto y la integración todavía deben construirse en E01; este paquete organiza el trabajo y no afirma haberlo ejecutado.
