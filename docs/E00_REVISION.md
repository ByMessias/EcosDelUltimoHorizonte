# E00: propuesta preparada para revisión humana

Fecha: 2026-10-24. Versión documental: E00 revisión 1. Estado: pendiente de revisión humana; no aceptada. Sin commit disponible. Solo preparación documental; E01 no iniciada.

## Capacidad y organización

Confirmado por el usuario: tres integrantes, experiencia inicial y 20 horas por persona y semana durante ocho semanas: 60 horas semanales y 480 totales. El plan reserva 270 horas de construcción y 210 de aprendizaje, integración, revisión, correcciones y cierre. No son garantías de productividad. E00 dispone de 10 horas humanas (A 4, B 3, C 3); no se contabilizan como consumidas por esta preparación automática.

La raíz contiene instrucciones, plan, README, vista HTML del plan, prompt inicial y ejemplo de versiones. docs contiene alcance, etapas, estado, herramientas, QA y fuentes; docs/referencia conserva el GDD extenso y conceptos de enemigos. plantillas contiene TAREA.md y BUG.md. La organización es adecuada para planificación. Se añade este informe y docs/evidencias para trazabilidad; no se reorganizan ni sobrescriben referencias.

No existen .git, project.godot ni tool_versions.json en el inventario. Git informa que la carpeta no es un repositorio: no puede comprobarse historial, rama ni diferencias contra un commit. El ejemplo de versiones existe y se declara propuesta no validada. Crear el proyecto, fijar versiones y preparar el repositorio corresponden a E01 tras aceptación y encargo. La vista LEER_PLAN.html permanece como presentación del plan original; el estado actual está en docs/ESTADO.md.

## Alcance que se propone aceptar

Juego individual en español para Windows de 64 bits, teclado y mando, pixel art sencillo con base 320 × 180. Primera partida objetivo de 60–90 minutos, pendiente de medición. Dieciocho salas distribuidas en tres sectores; no las 72 del GDD.

| Sector de producción | Salas y contenido |
|---|---|
| Primero, S01–S06 | Refugio, Canal, Taller abandonado, Centinela, Registro cerrado y Compuerta. Enseña Eco; Centinela entrega Ruptura H1; S05 es ramal opcional con registro de Orun y mejora. |
| Segundo, S07–S12 | Barrio de Veya, Mercado, Regulador, Puente, Testimonio y Estación. Ancla H3 en S09; puente permanente de Lyra; S11 es ramal con testimonio y mejora. |
| Tercero, S13–S18 | Laboratorio, Mara, Archivo final, Antesala, Horizonte y Cierre. Revelación N-0, ensayo de descarga, dos jefes de dos fases y elección segura. |

La ruta principal tiene 16 salas; S05 parte de S03 tras H1 y S11 de S10. Seis checkpoints: S01, S06, S07, S12, S16 y S18; este último recupera técnicamente la decisión, y Continuar tras un final vuelve a S16. Tres atajos: S06–S01, S12–S06 y S16–S12. No hay viaje rápido.

Incluye movimiento, salto variable, esquiva terrestre, combate y curación; Pulso y Ancla, con terminales obligatorios alimentados para evitar bloqueos por energía cero. Tres enemigos (Acechador, Guardián, Devorador), un minijefe (Centinela), dos jefes (Mara, Horizonte), tres encargos y tres finales estáticos con texto. Archivo y Olvido no requieren encargos; Transformación exige ORUN_LISTO, LYRA_LISTA, VEYA_LISTA y DESCARGA_PROBADA. Guardado de una campaña con recuperación, mapa y diario derivados del progreso, opciones y accesibilidad incluidas.

Se posponen las regiones restantes, doble salto, Dash Resonante, Reflejo, Eco Inverso, Resonancia Máxima, Forma Resonante, tiendas, moneda, viaje rápido, variantes enemigas, doblaje, cinemáticas complejas, multijugador y otras plataformas. Tampoco se añaden salto de pared, agarre de borde o dash aéreo. Los conceptos no son sprites finales.

Completo significa campaña exportada recorrible, 18 salas y tres finales, sin fallos críticos conocidos ni pérdida de partidas o bloqueos, controles y ajustes funcionales, arte/audio y licencias presentes, fuentes reconstruibles y revisión conjunta. Las semanas 7 y 8 se reservan para pruebas y cierre. Cada etapa requiere aceptación humana; el calendario no autoriza saltarlas.

## Decisiones concretas pendientes

| ID | Decisión que debe registrar el equipo | Responsable propuesto | Estado |
|---|---|---|---|
| D01 | Aceptar las 18 salas, tres sectores, encuentros, finales, plataforma, exclusiones y criterio de completo descritos arriba, o enumerar cambios y revisar presupuesto. | Los tres | Pendiente |
| D02 | Asignar nombres a A, B y C, y confirmar quién integra y quién registra la revisión conjunta. | Los tres | Pendiente |
| D03 | Fijar fecha efectiva de inicio y entrega ocho semanas después, jornadas disponibles y momento de revisión de cada etapa. | Los tres | Pendiente |
| D04 | Confirmar carpeta/copia de trabajo, repositorio privado y titular previsto; A integraría y B/C usarían copias separadas. No se crea ni publica nada en E00. | A y equipo | Pendiente |
| D05 | Aclarar si «muerte de Veya» en S11 significa descubrir su muerte previa o un acontecimiento nuevo: debe seguir siendo posible regresar a S07 y grabar su relato. Conservar las consecuencias de los finales. | B, revisión conjunta | Pendiente |
| D06 | Validar que el catálogo mínimo de arte/audio cabe en el tiempo disponible y acordar reutilización y prioridades. | C, revisión de B | Pendiente |
| D07 | Aceptar las reglas de recorte del plan y su revisión humana: simplificar combate si falla semana 2; considerar 12 salas si falla semana 3; reducir patrones/encargos si falla semana 5; renegociar entrega si faltan sistemas en semana 6. Ningún recorte se aplica ahora. | Los tres | Pendiente |

Las herramientas nombradas en el plan son candidatas, no versiones verificadas ni una instalación autorizada en esta entrega. Su compatibilidad se comprobará en E01. No se requiere elegir nuevas dependencias para cerrar este informe.

## Asignaciones y tareas iniciales de E00

Los roles son propuestas del plan; faltan los tres nombres y los nombres de revisores. Las siguientes tareas son revisión humana pendiente, no trabajo ya realizado ni encargos enviados a otras personas. Su alcance de edición es documental: este informe, ESTADO.md y, solo cuando haya decisión explícita, ALCANCE_V8.md.

| ID | Responsable / revisor propuestos | Horas | Dependencia | Resultado y aceptación |
|---|---|---:|---|---|
| E00-A1 | A (nombre pendiente) / B (pendiente) | 2 | Lectura del paquete | Revisar sistemas, dependencias y riesgos; listar dudas concretas sobre guardado, Ecos y finales sin implementar. |
| E00-A2 | A / C, nombres pendientes | 1 | A1 | Proponer carpeta, repositorio, copias y responsable de integración; dejar D04 listo para decisión, sin crear entorno. |
| E00-A3 | A / los tres | 1 | A2, B2 y C2 | Registrar decisiones, nombres y fechas de aceptación o corrección; cerrar E00 solo si satisface sus tres criterios. |
| E00-B1 | B / A, nombres pendientes | 2 | Lectura de V8 | Revisar las 18 salas, retorno H1/H3, encargos y desenlaces; proponer texto inequívoco para D05. |
| E00-B2 | B / C, nombres pendientes | 1 | B1 | Confirmar conservación narrativa, exclusiones y criterios de aceptación; aportar decisión D01 y D07. |
| E00-C1 | C / B, nombres pendientes | 2 | Lectura de V8 | Estimar horas por familia de recursos y reutilización; separar producción, revisión e integración, sin crear sprites finales. |
| E00-C2 | C / A, nombres pendientes | 1 | C1 | Identificar recursos prioritarios y riesgos de licencia/legibilidad; presentar D06 y registrar aceptación o ajustes. |

Total: A 4 h, B 3 h, C 3 h. Reparto de revisores propuesto, pendiente de confirmar. No hay tareas remotas creadas ni asignaciones nominales inventadas.

Base del inventario para C: un conjunto de Nero con los estados enumerados en V8; tres enemigos; Centinela reutilizando Guardián; Mara; Horizonte modular; tres familias de escenarios; retratos sencillos, interfaz, efectos y tres epílogos. Audio: tres ambientes, tres bucles musicales, dos variaciones de combate y efectos reutilizables. Falta estimar fotogramas, horas y procedencia/licencia por recurso: contar familias no demuestra que quepan en el calendario.

## Riesgos y condiciones para continuar

La experiencia inicial, el guardado recuperable, las combinaciones de Ecos/finales y la animación concentran riesgo. Priorizar aprendizaje y componentes pequeños; no consumir el margen de QA para ampliar contenido. La duración objetivo necesita pruebas y no se deduce del número de salas. A debe revisar la complejidad y C la carga antes de aceptar compromisos. No se detectan conflictos entre las cantidades principales del plan y V8; la secuencia de Veya requiere aclaración humana, no una corrección narrativa asumida.

El apartado «primeros dos días» del plan incluye acciones de E01/E02; solo se pueden ejecutar después de aceptar y encargar cada etapa. Próxima etapa posible: E01, todavía pendiente y no autorizada por esta preparación.

## Revisión manual de esta entrega (cinco minutos)

1. Comparar las tres filas de sectores con S01–S18 en ALCANCE_V8.md y comprobar checkpoints, atajos y exclusiones.
2. Revisar D01–D07; anotar decisiones o correcciones y resolver la secuencia de Veya.
3. Completar nombres de A/B/C, revisores, inicio y entrega. Ratificar disponibilidad ya confirmada.
4. Comprobar que las tareas suman 10 horas y que no incluyen instalación ni código.
5. Registrar en ESTADO.md nombre, fecha, resultado y evidencia. Si faltan decisiones o responsables, mantener E00 pendiente; no iniciar E01.

Revisión humana: nombres pendientes; fecha pendiente; resultado pendiente. La preparación documental no cumple por sí sola la aceptación de E00.
