# Pruebas y entrega

## Condición común de una tarea terminada

Requisito implementado, cambios revisables, importación sin errores relevantes, pruebas de comportamiento pertinentes, instrucciones manuales y evidencia de ejecución. Estado final del agente: pendiente de revisión humana. La persona revisora registra nombre, fecha, versión y resultado. Una prueba no ejecutada se deja pendiente.

## Matriz mínima

| ID | Tipo | Caso | Criterio |
|---|---|---|---|
| QA01 | Manual | Movimiento con teclado y mando | Saltos y esquiva predecibles; sin atasco en bordes |
| QA02 | Automática y manual | Eco con volumen ocupado | No aparece dentro del actor ni cobra antes de activarse |
| QA03 | Automática | Caducidad y pausa | Tiempo se detiene con pausa y continúa sin reiniciarse |
| QA04 | Manual | Energía cero en cada acceso obligatorio | Todos se superan por energía local o ruta válida |
| QA05 | Automática | Varios impactos coincidentes | Solo daño permitido durante invulnerabilidad |
| QA06 | Automática | Curación interrumpida | No cobra ni cura; tiempo de acción se respeta |
| QA07 | Automática | Objeto recogido dos veces tras cargar | Una recompensa y un estado persistente |
| QA08 | Automática | Guardado incompleto o inválido | Recupera copia o informa; no borra la válida |
| QA09 | Manual | Morir después de abrir un atajo | Atajo sigue abierto; enemigos comunes se reinician |
| QA10 | Manual | Ruta de S01 a S18 con mejoras mínimas | No exige habilidades pospuestas |
| QA11 | Automática | Todas las combinaciones de cuatro requisitos de final | Transformación solo aparece con los cuatro; básicos disponibles |
| QA12 | Automática y manual | Final, salir y continuar | Final visto persiste; campaña regresa al punto previo previsto |
| QA13 | Manual | Elegir nueva campaña con otra existente | Confirmación clara; cancelar conserva la anterior |
| QA14 | Manual | Reasignación, audio y asistencia | Persisten y no bloquean finales |
| QA15 | Manual | Imágenes y ataques a escala real | Siluetas y señales comprensibles sin ampliar |
| QA16 | Manual | Exportación desde copia limpia | No depende de archivos locales ausentes |
| QA17 | Manual | Ejecución en otro equipo disponible | Arranca, guarda y carga sin editor instalado |
| QA18 | Medición | Salas con máxima carga prevista | Registrar FPS y tiempos; objetivo 60 FPS en equipo de referencia acordado |
| QA19 | Manual | Cerrar después de vencer jefe final, antes de decidir | Recupera decisión válida; no otorga victoria a una partida sin ella |
| QA20 | Revisión | Archivos de distribución y licencias | No incluyen credenciales, cachés ni herramientas de desarrollo innecesarias |

Los tests usan una carpeta aislada identificada como datos de prueba. Nunca se eliminan user:// o partidas del usuario para obtener un resultado limpio. La captura de un log sin error no demuestra QA10, QA15 o QA17.

## Gravedad de incidencias

Crítica: pérdida de datos, cierre frecuente o bloqueo de avance. Alta: mecánica obligatoria incorrecta o jefe imposible en una condición normal. Media: una función secundaria falla sin bloquear campaña. Baja: defecto visual o de texto que no impide comprender.

No entregar con críticas o altas conocidas sin resolver. Las medias requieren decisión expresa del equipo y explicación al usuario si afectan la experiencia. Las bajas pueden quedar registradas con corrección posterior. No rebajar gravedad solo para cerrar una etapa.

## Revisión del primer fragmento

Una persona que no leyó el diseño intenta jugar sin instrucciones verbales. Registrar si entiende el objetivo, identifica el Eco, anticipa caducidad y sabe regresar al checkpoint. No hay un porcentaje mágico de aprobación con una sola persona: usar la observación para corregir obstáculos concretos y repetir los casos afectados.

## Revisión de campaña

Al menos una partida nueva completa, una con cargas intermedias y ejecución de cada final desde estados preparados legítimos. Las ayudas de depuración pueden acelerar comprobaciones de lógica, pero no sustituyen al menos una ruta completa sin saltos. Repetir con mando la navegación y encuentros principales.

## Contenido de una entrega

- Versión visible y commit asociado.
- Ejecutable y archivos necesarios para ejecutarlo.
- Fuentes y versiones de herramientas suficientes para reconstrucción.
- Instrucciones de controles y ubicación de datos de guardado.
- Créditos y licencias de motor, addons y recursos usados.
- Registro de pruebas, requisitos medidos y problemas menores conocidos.
- Copia anterior de la versión distribuida para poder revertir.

Codex puede preparar un borrador de página de itch.io; una persona decide publicar y verifica visibilidad. Crear un archivo de entrega no implica autorización para subirlo a una cuenta externa.
