# Estado del proyecto

E00 a E08 y ANIM-V01 aceptadas como base para continuar. ARTE-V02 conserva pulido visual diferido. E09 y E10 implementadas en entrega conjunta 0.5.0-e09-e10, pendientes de revisión del resultado. E11 no iniciada.

ARTE-V02 fue aceptada para continuar por el usuario el 2026-10-25. Indicó que hay detalles visuales que pueden corregirse a futuro, sin enumerarlos; no se inventa una lista de fallos concretos. Ver INCIDENCIAS_VISUALES.md. ARTE-V01 queda como referencia histórica sustituida.

E09/E10 completan el último sector con Mara y Horizonte de dos fases, revelación N-0, ensayo alimentado, tres encargos, diario, elección segura y tres epílogos. Los marcadores del último sector se sustituyen en la escena principal; las escenas anteriores son referencias históricas. La revisión del material del equipo permanece en REVISION_EQUIPO_PRUEBA1.md.

## Equipo

A integración técnica: pendiente de asignar nombre.
B diseño y narrativa: pendiente de asignar nombre.
C arte sonido y revisión: pendiente de asignar nombre.
Disponibilidad confirmada: 20 horas por persona y semana.
Inicio efectivo y fecha de entrega: pendientes de fijar por el equipo.
Alcance V8 de 18 salas: aceptado por el usuario al encargar E01.

## Seguimiento

| Etapa | Semana | Estado | Revisor y fecha | Evidencia |
|---|---:|---|---|---|
| E00 Confirmar alcance y equipo | 1 | Aceptada por el usuario | Usuario, 2026-10-24 | [Revisión E00](E00_REVISION.md) y [evidencia](evidencias/E00_2026-10-24.md) |
| E01 Entorno reproducible y prueba de Godot | 1 | Aceptada por el usuario | Usuario, 2026-10-24 | [Informe E01](evidencias/E01_INFORME.md) |
| E02 Nero y cámara | 1 | Aceptada por el usuario | Usuario, 2026-10-24 | [Informe E02](evidencias/E02_INFORME.md) |
| E03 Mecánica central de Ecos | 2 | Aceptada por el usuario | Usuario, 2026-10-24 | [Informe E03](evidencias/E03_INFORME.md) |
| E04 Combate y guardado mínimo | 2 | Aceptada por el usuario | Usuario, 2026-10-24 | [Informe E04](evidencias/E04_INFORME.md) |
| E05 Primer sector representativo | 3 | Aceptada por el usuario | Usuario, 2026-10-24 | [Informe E05](evidencias/E05_INFORME.md) |
| E06 Mapa completo provisional | 3 | Aceptada como base para continuar E07 | Usuario, 2026-10-25, al autorizar siguiente etapa | [Informe E06](evidencias/E06_INFORME.md) |
| ARTE-V01 Referencia visual antes de E07 | 3–4 | Sustituida por ARTE-V02 | Elección de recursos del usuario, 2026-10-25 | [Guía histórica](DIRECCION_ARTISTICA_V01.md) |
| ARTE-V02 Recursos del equipo y presentación | 3–4 | Aceptada para continuar; pulido diferido | Usuario, 2026-10-25 | [Integración](ARTE_V02_INTEGRACION.md) e [informe](evidencias/ARTE_V02_INFORME.md) |
| E07 Segundo sector y Ancla | 4 | Aceptada para continuar | Usuario, 2026-10-27, al pedir siguiente etapa | [Diseño](E07_DISENO.md) e [informe](evidencias/E07_INFORME.md) |
| E08 Tres enemigos y adaptación visual | 4 | Aceptada como base para continuar | Usuario, 2026-11-25, autorización conjunta y aprobación positiva | [Diseño](E08_DISENO.md) e [informe](evidencias/E08_INFORME.md) |
| ANIM-V01 Pulido de movimiento sobre E08 | 4 | Aceptada como base para continuar | Usuario, 2026-11-25 | [Guía](ANIMACIONES_V01.md) e [informe](evidencias/ANIM_V01_INFORME.md) |
| E09 Mara Horizonte y ruta final | 5 | Implementada; revisión de resultado pendiente | Encargo conjunto autorizado, 2026-11-25 | [Diseño conjunto](E09_E10_DISENO.md) e [informe](evidencias/E09_E10_INFORME.md) |
| E10 Encargos y Transformación | 5 | Implementada; revisión de resultado pendiente | Encargo conjunto autorizado, 2026-11-25 | [Diseño conjunto](E09_E10_DISENO.md) e [informe](evidencias/E09_E10_INFORME.md) |
| E11 Interfaz sonido y accesibilidad | 6 | Pendiente | Sin revisión | Sin ejecución |
| E12 Alfa y congelación de contenido | 6 | Pendiente | Sin revisión | Sin ejecución |
| E13 Pruebas externas y corrección | 7 | Pendiente | Sin revisión | Sin ejecución |
| E14 Candidato final reproducible | 8 | Pendiente | Sin revisión | Sin ejecución |
| E15 Paquete y entrega | 8 | Pendiente | Sin revisión | Sin ejecución |

## Entorno

tool_versions.json: completado con versiones comprobadas en E01.
Godot estándar 4.7.2: importación, ejecución y exportación comprobadas.
MCP Godot existente: conservado y comprobado con creación, ejecución, error y recuperación.
Git local main inicializado; sin remoto ni identidad de autor configurada. Acceso compartido pendiente.

## Última entrega

Entrega actual: 0.5.0-e09-e10. Último sector, dos jefes de dos fases, tres encargos, diario, ensayo de descarga, elección segura, tres epílogos y recuperación/continuación desde S16. Guardado schema 2 con lectura de schema 1 y copia previa de migración. Regresión: 104 pruebas y 1.349 aserciones; render de 17 vistas y prueba de los tres finales en el ejecutable. Ejecutable entregas/Ecos-E09-E10.exe; accesos aislados entregas/Probar-E09-E10.cmd y entregas/Probar-Finales.cmd. Sin commit; índice previo conservado. E09/E10 pendientes de revisión del resultado; E11 no iniciada.

## Decisiones y recortes

2026-11-25 — Usuario: «vamos a seguir con la etapas 09 y 10 a la vez» y «todos lo que necesite aprovacion esta positivo». Se acepta E08/ANIM-V01 como base y se autoriza ejecutar E09 y E10 sin una parada de aprobación intermedia. No se inventan pruebas humanas ni nombres. Se entrega una sola campaña y ejecutable para ambas etapas; no se inicia E11. Se implementa transición al 50 % de vida, daños 12/14 y tiempos ajustables como decisiones propias dentro de V8. El estado de cierre y la instantánea S16 se guardan juntos con historial separado de la instantánea; schema 2 conserva recuperación del formato previo. Los textos respetan la pérdida de Veya y de la interfaz resonante de Nero en Transformación.

2026-10-27 — Usuario: «quiero que trabaje en todas las animcaciones para que se sienta epico el juego, que cada movimiento sea atractivo y llamativo, tanto de los personajes como los enemigos». Autoriza ANIM-V01 como subtarea visual sobre E08, sin aceptación implícita de E08 ni inicio de E09. Se reutilizan los atlas existentes y se añaden poses y efectos en código, conservando reglas y tiempos. Las figuras de una sola imagen reciben movimiento sutil; no se inventan ciclos completos. F8 reduce efectos durante la sesión; la persistencia de opciones sigue en E11. Entrega pendiente de revisión humana.

2026-10-27 — Usuario: «sigue con la siguiente etapa». Se registra aceptación de E07 para continuar y autorización de E08. No se inventan observaciones o pruebas humanas. Se implementa únicamente E08 y sus dependencias; se conserva el pulido visual diferido. Guardián: 60 PV y defensa frontal vulnerable a H1/espalda; Devorador: 40 PV y golpe 8. La referencia «drenaje 15» se concreta provisionalmente en 15 RES/s durante un máximo de 1,4 s por canalización; alcance y avisos quedan ajustables en recursos. No se adelanta E09.

2026-10-25 — Usuario: «uff perfecto, hay varios detalle pero se pueden corregir a futuro, prosigue con la siguiente etapa». Se registra aceptación operativa de la base actual E06/ARTE-V02 y autorización de E07. No se inventan resultados de pruebas humanas, nombres o defectos específicos. Se difiere el pulido visual no detallado. Se implementa únicamente E07 y sus dependencias; E08 requiere nueva revisión/autorización al finalizar esta entrega.

2026-10-25 — Usuario elige aprovechar los recursos del proyecto del equipo, mantener las mecánicas actuales, adaptar las animaciones y preparar la parte visual antes de continuar las etapas. Se autoriza ARTE-V02: normalización de atlas y pivotes, escenarios, presentación y recursos de etapas futuras. No autoriza aprobar su acabado en nombre del usuario ni implementar sistemas de E07–E11 por anticipado. No se añaden carrera separada, agacharse ni dash aéreo. El original ecos-prueba-1 se conserva; el trabajo se integra en este proyecto con registros de procedencia.

2026-10-24 — Usuario encarga iniciar ahora los detalles visuales para evitar problemas posteriores. Se añade una muestra independiente entre E06 y E07 para revisar dirección artística; no se interpreta como aprobación automática de E06, del estilo propuesto ni de nuevas etapas. No cambia el alcance de 18 salas. La escena de muestra no usa partidas de campaña. Entrega artística: arte-v01, sin commit ni cambios en el índice previo.

Registrar aquí fecha, responsable, decisión, motivo y archivos afectados. No convertir una propuesta de Codex en aprobación humana.

2026-10-24 — Usuario: confirma tres integrantes con experiencia inicial, 20 horas semanales por persona durante ocho semanas (480 horas humanas). Encarga únicamente E00, sin instalaciones ni programación. Registro: este estado y E00_REVISION.md. Nombres, inicio y entrega siguen pendientes. No hay aprobación explícita de las 18 salas ni recortes aprobados.

2026-10-24 — Usuario: «E00 está revisada y aceptada». Autoriza E01, incluidas herramientas, Git, MCP, pruebas y exportación; exige revisión antes de E02. Los nombres de roles no se inventan y siguen pendientes de registro.

Entrega anterior: E01 revisión 1; consultar docs/evidencias/E01_INFORME.md y tool_versions.json. Git local main, sin remoto ni identidad de autor configurada; no se publica ni crea una cuenta.

2026-10-24 — Usuario: «Todo funciono, puedes proseguir con la siguiente etapa». Se registra aceptación de E01 y autorización de E02; no se inventan resultados por dispositivo ni nombres de revisores. E02 queda pendiente de revisión humana.

2026-10-24 — Usuario: «Todo funciono, puedes proseguir con la siguiente etapa», tras entrega E02. Se registra aceptación de E02 y autorización de E03. E03 pendiente de revisión humana; no se inventan pruebas físicas ni nombres.

2026-10-24 — Usuario acepta E03 al indicar «Todo funciono, puedes proseguir con la siguiente etapa» tras su entrega. Se autoriza E04. Se ejecuta por E04a, E04b y E04c con comprobaciones intermedias; E04 queda pendiente de revisión humana.

2026-10-24 — Usuario: «todo funcionando correctamente, puedes proseguir con la siguiente etapa», tras E04. Se acepta E04 y se autoriza E05. Entrega v0.1 pendiente de revisión humana. Sin cambio del alcance de 18 salas. El guardado v0.1 usa campaign_v01.json para conservar la partida de ensayo E04.

2026-10-24 — Usuario acepta E05: «vale hice la prueba y todo funciono, sigue con siguiente parte». Se registra el resultado comunicado, sin inventar participantes, tiempos u observaciones no aportadas. Autoriza E06; queda pendiente de revisión humana.
