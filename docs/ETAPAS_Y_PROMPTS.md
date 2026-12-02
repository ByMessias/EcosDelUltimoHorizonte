# Etapas e instrucciones para Codex

Estas fichas se ejecutan después de que una persona confirme la anterior. Las tareas internas pueden dividirse en sesiones de una a tres horas. Los presupuestos son horas humanas de equipo e incluyen revisión; no representan tiempo de generación de la IA.

## Contrato común de cada encargo

Leer AGENTS.md, docs/ALCANCE_V8.md y docs/ESTADO.md; inspeccionar cambios existentes; identificar dependencias aceptadas; implementar solo lo encargado; ejecutar comprobaciones; corregir errores dentro del alcance; entregar evidencia y pasos manuales; dejar pendiente de revisión humana. No marcar etapas aceptadas por cuenta propia.

Si una herramienta no está disponible, indicar la limitación y continuar por medios autorizados que permitan verificar el mismo requisito. No inventar pruebas, capturas ni éxitos de conexión.

## E00 Confirmar alcance y equipo

Semana 1. Presupuesto A 4 h, B 3 h y C 3 h; total 10 h. Dependencias: ninguna.

**Objetivo:** Decidir qué juego se terminará con las 480 horas disponibles.

**Trabajo:** Leer el alcance V8; registrar qué se conserva y pospone; asignar A, B y C; dividir las primeras tareas y documentar riesgos de alcance. Conservar la referencia original.

**Equipo:** A revisa dependencias y preparación; B revisa adaptación narrativa; C estima el catálogo visual mínimo.

**Aceptación:**

- Hay una decisión humana explícita sobre las 18 salas.
- Los tres roles tienen responsable y 20 horas semanales confirmadas.
- Las exclusiones, etapas y criterio de completo no se contradicen.

**Entrega:** Documentos de alcance y estado revisados; sin cambios de motor o instalaciones.

**Mensaje listo para Codex:**

> Lee AGENTS.md, docs/ALCANCE_V8.md, docs/ESTADO.md y esta ficha E00. Ejecuta únicamente E00. No programes el juego ni instales herramientas. Prepara la decisión de alcance, asignaciones y tareas iniciales. Distingue propuestas de decisiones aceptadas y entrega los puntos concretos que el equipo debe revisar. Aplica el contrato común. Devuelve pruebas reales y revisión pendiente; no avances a la siguiente etapa.

## E01 Entorno reproducible y prueba de Godot

Semana 1. Presupuesto A 8 h, B 6 h y C 6 h; total 20 h. Dependencias: E00.

**Objetivo:** Demostrar que podemos crear, ejecutar, verificar y exportar una escena.

**Trabajo:** Localizar o preparar Godot y plantillas; configurar el repositorio y versiones; preparar MCP y probarlo en escena de ensayo; crear verificación por ejecutable; instalar GUT y demostrar un caso correcto y uno fallido.

**Equipo:** A prepara herramientas; B documenta reproducción en otra copia; C comprueba importación de una imagen y ejecución con mando disponible.

**Aceptación:**

- Godot abre y ejecuta una escena de prueba.
- Existe exportación Windows que arranca fuera del editor.
- MCP funciona con evidencia o queda documentado el respaldo por archivos y CLI.
- La prueba deliberadamente fallida se detecta; no quedan tests falsos fallando.
- Una segunda copia obtiene los archivos necesarios sin cachés locales.

**Entrega:** tool_versions.json, escena de ensayo, scripts de verificación, primera exportación y registro de conexión.

**Mensaje listo para Codex:**

> Lee AGENTS.md, docs/ALCANCE_V8.md, docs/ESTADO.md y esta ficha E01. Ejecuta E01 con las rutas verificadas de este equipo. Sigue docs/HERRAMIENTAS_Y_CONFIGURACION.md. Antes de añadir configuración revisa la existente y conserva sus entradas. No inventes operaciones MCP. No declares conexión por aparecer en una lista: ejecuta la prueba completa. Si el puente no queda operativo dentro del presupuesto, deja una vía directa de Godot que permita continuar. Aplica el contrato común. Devuelve pruebas reales y revisión pendiente; no avances a la siguiente etapa.

## E02 Nero y cámara

Semana 1. Presupuesto A 8 h, B 11 h y C 11 h; total 30 h. Dependencias: E01.

**Objetivo:** Mover a Nero de forma controlable en una sala gris.

**Trabajo:** Crear controlador, entrada, salto variable, esquiva y cámara; separar parámetros; preparar recorrido con bordes y obstáculos; establecer escala visual provisional.

**Equipo:** A integra controlador; B diseña y juega el recorrido; C valida escala y silueta de Nero.

**Aceptación:**

- Teclado y mando producen acciones equivalentes.
- No hay atasco reproducible en esquinas ni salto perdido por cámara.
- Las tolerancias de salto funcionan según datos.
- La escena exportada conserva el comportamiento.

**Entrega:** Nero provisional, sala de prueba y valores de movimiento registrados.

**Mensaje listo para Codex:**

> Lee AGENTS.md, docs/ALCANCE_V8.md, docs/ESTADO.md y esta ficha E02. Implementa únicamente el movimiento y cámara del alcance V8. Usa gráficos provisionales y una escena de prueba. No añadas doble salto, salto de pared o dash aéreo. Ejecuta la escena y entrega un recorrido manual reproducible para revisar control y colisiones. Aplica el contrato común. Devuelve pruebas reales y revisión pendiente; no avances a la siguiente etapa.

## E03 Mecánica central de Ecos

Semana 2. Presupuesto A 10 h, B 8 h y C 6 h; total 24 h. Dependencias: E02.

**Objetivo:** Activar y utilizar una plataforma temporal con reglas seguras.

**Trabajo:** Implementar selección, estados, energía local y personal, duración, ocupación y recuperación tras caída. Añadir tests de estado, caducidad y pausa.

**Equipo:** A construye Echo; B diseña tres situaciones de uso; C crea silueta, activación y aviso de caducidad.

**Aceptación:**

- Activación ocupada espera sin cobrar.
- Pausa no reinicia temporizadores.
- Energía cero no bloquea terminal obligatorio.
- Cambiar de sala limpia los estados temporales.
- La desaparición tiene aviso y caída recuperable.

**Entrega:** Componente Echo reutilizable y tres situaciones de prueba.

**Mensaje listo para Codex:**

> Lee AGENTS.md, docs/ALCANCE_V8.md, docs/ESTADO.md y esta ficha E03. Implementa Pulso y la plataforma Eco de V8. No incluyas Ancla todavía. Prioriza colisiones y transiciones verificables. Comprueba energía cero, volumen ocupado, pausa y salida de sala. Entrega tests y una demostración que B pueda revisar en cinco minutos. Aplica el contrato común. Devuelve pruebas reales y revisión pendiente; no avances a la siguiente etapa.

## E04 Combate y guardado mínimo

Semana 2. Presupuesto A 10 h, B 12 h y C 14 h; total 36 h. Dependencias: E03.

**Objetivo:** Cerrar el ciclo jugar, recibir daño, morir, guardar y continuar.

**Trabajo:** Dividir en E04a daño y ataques; E04b Acechador y recurso; E04c checkpoints y persistencia. Integrar UI provisional, objeto único y copia de recuperación.

**Equipo:** A implementa con Codex; B revisa respuesta y recorridos; C reproduce errores y señales de daño.

**Aceptación:**

- No se acumulan impactos durante invulnerabilidad.
- Curación respeta coste e interrupción.
- Acechador anticipa su salto.
- Muerte restaura checkpoint y conserva progreso único.
- Guardado inválido no destruye una copia válida.
- Los tests usan datos aislados.

**Entrega:** Combate mínimo, Acechador, checkpoint, guardado y pruebas de regresión.

**Mensaje listo para Codex:**

> Lee AGENTS.md, docs/ALCANCE_V8.md, docs/ESTADO.md y esta ficha E04. Ejecuta E04 por subtareas comprobables: primero daño y ataques, después Acechador y Resonancia, finalmente guardado y muerte. Conserva el comportamiento de E02 y E03. No pases a producir nuevas salas. Verifica recarga, duplicación de objetos y recuperación de un guardado de prueba dañado. Aplica el contrato común. Devuelve pruebas reales y revisión pendiente; no avances a la siguiente etapa.

## E05 Primer sector representativo

Semana 3. Presupuesto A 12 h, B 10 h y C 8 h; total 30 h. Dependencias: E04.

**Objetivo:** Entregar una experiencia corta que demuestre el juego.

**Trabajo:** Construir S01 a S06 con Centinela, H1, atajo, conversación y una mejora. Integrar un conjunto visual de referencia y exportar.

**Equipo:** A integra y corrige; B dirige prueba de comprensión; C termina presentación suficiente del fragmento.

**Aceptación:**

- El fragmento se recorre sin instrucciones del desarrollador.
- Centinela puede vencerse sin H1 y la entrega después.
- El atajo funciona al volver y cargar.
- Arte y señales permiten entender el Eco.
- La prueba externa produce observaciones registradas, no solo una nota.

**Entrega:** Versión v0.1 del primer sector y revisión del alcance con tiempo real empleado.

**Mensaje listo para Codex:**

> Lee AGENTS.md, docs/ALCANCE_V8.md, docs/ESTADO.md y esta ficha E05. Construye el primer sector V8 y entrega una exportación numerada. Reutiliza componentes existentes. Conserva el minijefe sencillo y enseña H1 después de vencerlo. Marca cualquier recurso provisional. No declares divertida o comprensible la experiencia sin la revisión humana prevista. Aplica el contrato común. Devuelve pruebas reales y revisión pendiente; no avances a la siguiente etapa.

## E06 Mapa completo provisional

Semana 3. Presupuesto A 8 h, B 10 h y C 12 h; total 30 h. Dependencias: E05.

**Objetivo:** Comprobar la estructura de las 18 salas antes de producir su acabado.

**Trabajo:** Añadir S07 a S18 con geometría básica, puertas, seis checkpoints y atajos. Usar sustitutos explícitos para contenido todavía no implementado. Validar IDs y conexiones.

**Equipo:** A hace validación estructural; B diseña recorridos; C fija módulos reutilizables de escenarios.

**Aceptación:**

- Existen exactamente las salas previstas y no hay IDs duplicados.
- Cada conexión tiene llegada segura y regreso previsto.
- Los tres atajos tienen apertura persistente.
- Los sustitutos no se presentan como jefes terminados.
- Se documentan todos los bloqueos y su habilidad.

**Entrega:** Mapa completo gris, lista de conexiones y carga de contenido pendiente.

**Mensaje listo para Codex:**

> Lee AGENTS.md, docs/ALCANCE_V8.md, docs/ESTADO.md y esta ficha E06. Implementa el mapa provisional de dieciocho salas del alcance V8. No copies las setenta y dos salas del GDD. Documenta dependencias H1 y H3. Si H3 o un jefe aún no existen, usa sustitutos solo de depuración claramente marcados y registra su eliminación futura. Aplica el contrato común. Devuelve pruebas reales y revisión pendiente; no avances a la siguiente etapa.

## E07 Segundo sector y Ancla

Semana 4. Presupuesto A 10 h, B 6 h y C 14 h; total 30 h. Dependencias: E06.

**Objetivo:** Completar la jugabilidad del barrio y bosque condensados.

**Trabajo:** Implementar H3 y completar S07 a S12, Veya y puente permanente de Lyra. Reutilizar reglas de Echo; comenzar contenido de misiones mediante IDs estables.

**Equipo:** A implementa H3; B comprueba rutas y narrativa; C termina el conjunto visual del segundo sector.

**Aceptación:**

- Ancla funciona con mantener y alternar.
- Ruptura de conexión muestra salida de 0,5 segundos.
- El recorrido obligatorio funciona con energía personal cero.
- Puente y mejora persisten.
- Se puede regresar a Veya y Refugio.

**Entrega:** Segundo sector jugable y Ancla cubierta por pruebas.

**Mensaje listo para Codex:**

> Lee AGENTS.md, docs/ALCANCE_V8.md, docs/ESTADO.md y esta ficha E07. Completa S07 a S12 e implementa H3 sin duplicar Echo. Respeta la energía local de recorridos obligatorios. Incluye las señales de Veya y el puente de Lyra, dejando sus estados preparados para E10. No añadas natación o rebobinado. Aplica el contrato común. Devuelve pruebas reales y revisión pendiente; no avances a la siguiente etapa.

## E08 Tres enemigos y adaptación visual

Semana 4. Presupuesto A 10 h, B 14 h y C 6 h; total 30 h. Dependencias: E07.

**Objetivo:** Cerrar el catálogo enemigo mínimo y su claridad visual.

**Trabajo:** Implementar Guardián y Devorador; integrar sprites de los tres arquetipos, hitboxes y animaciones; probar combinaciones limitadas.

**Equipo:** A integra estados y animaciones; B ajusta encuentros; C valida y corrige sprites preparados durante las semanas previas.

**Aceptación:**

- Guardián distingue frontal blindado y espalda.
- H1 rompe la defensa prevista.
- Devorador no drena a través de paredes.
- Ataques coinciden con señales y ventanas.
- No se importan tres enemigos adicionales del concepto.

**Entrega:** Catálogo de tres enemigos y pruebas de encuentros combinados.

**Mensaje listo para Codex:**

> Lee AGENTS.md, docs/ALCANCE_V8.md, docs/ESTADO.md y esta ficha E08. Termina Guardián y Devorador y conecta los sprites revisados. Usa los conceptos como referencias, no como sprites listos. Prueba el drenaje junto a una ruta de Eco. Mantén el máximo de tres tipos enemigos de V8. Aplica el contrato común. Devuelve pruebas reales y revisión pendiente; no avances a la siguiente etapa.

## E09 Mara Horizonte y ruta final

Semana 5. Presupuesto A 14 h, B 12 h y C 10 h; total 36 h. Dependencias: E08.

**Objetivo:** Hacer posible completar la campaña.

**Trabajo:** Completar S13 a S18 y los dos jefes de dos fases. Añadir revelación de Nero y acceso al cierre con elecciones básicas.

**Equipo:** A implementa fases; B revisa patrones y causalidad; C integra los recursos preparados de jefes y último sector.

**Aceptación:**

- Ningún jefe exige Reflejo o Forma Resonante.
- Los cambios de fase son legibles y reiniciables.
- Mara no muere al terminar el combate.
- Derrotar Horizonte solo desactiva defensas.
- La selección de final ocurre en un estado seguro.

**Entrega:** Campaña de principio a fin con Archivo y Olvido funcionales.

**Mensaje listo para Codex:**

> Lee AGENTS.md, docs/ALCANCE_V8.md, docs/ESTADO.md y esta ficha E09. Completa el último sector y los jefes mínimos definidos en V8. Dos fases por jefe y patrones reutilizables. Elimina sustitutos de esos encuentros. Implementa primero los dos finales siempre disponibles sin reescribir la lógica de progreso. Aplica el contrato común. Devuelve pruebas reales y revisión pendiente; no avances a la siguiente etapa.

## E10 Encargos y Transformación

Semana 5. Presupuesto A 6 h, B 8 h y C 10 h; total 24 h. Dependencias: E09.

**Objetivo:** Cerrar los tres desenlaces y sus condiciones.

**Trabajo:** Implementar encargos de Orun, Lyra y Veya, ensayo de descarga, diario y epílogos estáticos. Probar condiciones y continuación posterior.

**Equipo:** A conecta estados y persistencia; B revisa guion y requisitos; C prepara composición y lectura de los epílogos.

**Aceptación:**

- Objetos recogidos antes del diálogo se reconocen.
- Las dieciséis combinaciones de cuatro flags producen disponibilidad correcta.
- Las ayudas de dificultad no cambian acceso a finales.
- Continuar restaura S16 y conserva finales vistos.
- Cerrar en S18 recupera una decisión válida.

**Entrega:** Tres finales, requisitos visibles y pruebas automáticas y manuales.

**Mensaje listo para Codex:**

> Lee AGENTS.md, docs/ALCANCE_V8.md, docs/ESTADO.md y esta ficha E10. Implementa los tres encargos compactos y Transformación. Conserva el coste narrativo: Veya no resucita y Nero pierde la interfaz. Prueba todas las combinaciones de requisitos y el cierre de aplicación entre victoria, elección y epílogo. No uses un porcentaje oculto de coleccionables. Aplica el contrato común. Devuelve pruebas reales y revisión pendiente; no avances a la siguiente etapa.

## E11 Interfaz sonido y accesibilidad

Semana 6. Presupuesto A 12 h, B 10 h y C 8 h; total 30 h. Dependencias: E10.

**Objetivo:** Permitir que otra persona juegue sin ayuda del equipo.

**Trabajo:** Cerrar menú, pausa, mapa, diario, reasignación, volúmenes, subtítulos, reducción de destellos y asistencia. Integrar audio autorizado.

**Equipo:** A implementa opciones; B revisa comprensión; C mezcla sonido y revisa legibilidad.

**Aceptación:**

- Los controles se reasignan y persisten.
- Pausa y diálogo detienen correctamente el juego.
- Mapa y diario reflejan progreso real.
- Nueva partida no borra sin confirmación.
- Recursos tienen registro de origen y licencia.

**Entrega:** Interfaz completa y ajustes funcionales.

**Mensaje listo para Codex:**

> Lee AGENTS.md, docs/ALCANCE_V8.md, docs/ESTADO.md y esta ficha E11. Completa solamente las opciones y presentación comprometidas en V8. No añadas inventario, tienda o árbol de habilidades. Comprueba teclado y mando en menús, persistencia de opciones y lectura a la resolución objetivo. Aplica el contrato común. Devuelve pruebas reales y revisión pendiente; no avances a la siguiente etapa.

## E12 Alfa y congelación de contenido

Semana 6. Presupuesto A 8 h, B 10 h y C 12 h; total 30 h. Dependencias: E11.

**Objetivo:** Cerrar todo el contenido antes de las dos semanas de prueba.

**Trabajo:** Auditar salas, objetos, misiones y recursos; eliminar sustitutos; resolver carencias o registrar recortes aprobados; exportar alfa.

**Equipo:** A audita técnica; B recorre campaña; C termina recursos y créditos de contenido.

**Aceptación:**

- No quedan funciones completas por implementar.
- Los dieciocho recorridos y tres finales funcionan.
- No hay sustitutos de depuración visibles.
- Recortes constan en alcance y pruebas.
- La lista pendiente contiene correcciones, no una segunda campaña.

**Entrega:** Alfa completa y catálogo congelado.

**Mensaje listo para Codex:**

> Lee AGENTS.md, docs/ALCANCE_V8.md, docs/ESTADO.md y esta ficha E12. Audita el cumplimiento de V8 y entrega la alfa. Señala explícitamente lo que falte y no declares completa una función simulada. A partir de la aceptación de E12, admite únicamente correcciones y ajustes dentro del contenido acordado. Aplica el contrato común. Devuelve pruebas reales y revisión pendiente; no avances a la siguiente etapa.

## E13 Pruebas externas y corrección

Semana 7. Presupuesto A 20 h, B 20 h y C 20 h; total 60 h. Dependencias: E12.

**Objetivo:** Encontrar y corregir fallos de experiencia y progreso.

**Trabajo:** Probar con jugadores nuevos, registrar incidencias, reproducirlas, corregir causas y repetir regresiones. Mantener orden por gravedad.

**Equipo:** A dirige corrección con Codex; B observa jugadores; C registra y verifica incidencias visuales y de uso.

**Aceptación:**

- No hay bloqueos críticos conocidos ni pérdida de partidas.
- Cada corrección relevante tiene reproducción y verificación.
- Partidas nuevas y cargadas se prueban.
- Los problemas restantes tienen gravedad y decisión.
- No se amplía el catálogo.

**Entrega:** Beta y registro de correcciones verificadas.

**Mensaje listo para Codex:**

> Lee AGENTS.md, docs/ALCANCE_V8.md, docs/ESTADO.md y esta ficha E13. Trabaja en la incidencia de mayor prioridad que esté preparada. Reproduce antes de corregir; entrega evidencia de la causa y prueba del arreglo. Si el fallo no se reproduce, indica qué comprobaste. No declares cerradas incidencias humanas sin su revisión. Aplica el contrato común. Devuelve pruebas reales y revisión pendiente; no avances a la siguiente etapa.

## E14 Candidato final reproducible

Semana 8. Presupuesto A 12 h, B 12 h y C 12 h; total 36 h. Dependencias: E13.

**Objetivo:** Validar la versión que se entregará.

**Trabajo:** Exportar desde copia limpia; verificar rutas, guardados, mandos, finales y rendimiento; fijar versión y commit.

**Equipo:** A reconstruye y mide; B completa campaña; C revisa presentación en otro equipo disponible.

**Aceptación:**

- Copia limpia produce un ejecutable funcional.
- Las pruebas críticas pasan en la versión candidata.
- Se registran mediciones y equipos reales.
- No hay errores críticos o altos sin resolver.
- Todo cambio posterior tiene regresión asociada.

**Entrega:** Candidato final identificado, pruebas y lista de problemas menores.

**Mensaje listo para Codex:**

> Lee AGENTS.md, docs/ALCANCE_V8.md, docs/ESTADO.md y esta ficha E14. Prepara un candidato final desde una copia limpia y ejecuta la matriz de QA. No supongas compatibilidad con otro equipo si no se ha probado. Informa limitaciones reales, versión y resultados medidos. Aplica el contrato común. Devuelve pruebas reales y revisión pendiente; no avances a la siguiente etapa.

## E15 Paquete y entrega

Semana 8. Presupuesto A 8 h, B 8 h y C 8 h; total 24 h. Dependencias: E14.

**Objetivo:** Entregar un juego ejecutable y reconstruible.

**Trabajo:** Empaquetar binarios y fuentes, controles, créditos, licencias y notas; preparar borrador de distribución y copia de reversión.

**Equipo:** A valida paquete; B confirma contenido; C revisa presentación y materiales de publicación.

**Aceptación:**

- El paquete se extrae y ejecuta sin editor.
- Fuentes y versiones permiten reconstrucción.
- No incluye cachés, claves o herramientas internas innecesarias.
- Créditos y licencias están presentes.
- Los tres integrantes registran revisión final.

**Entrega:** Juego, fuentes, instrucciones y borrador de distribución.

**Mensaje listo para Codex:**

> Lee AGENTS.md, docs/ALCANCE_V8.md, docs/ESTADO.md y esta ficha E15. Prepara la entrega del candidato aprobado sin publicar automáticamente. Verifica el contenido del archivo distribuible y conserva la versión anterior. Entrega las instrucciones para ejecutar y reconstruir. Cualquier subida o publicación requiere la decisión explícita del equipo. Aplica el contrato común. Devuelve pruebas reales y revisión pendiente; no avances a la siguiente etapa.

