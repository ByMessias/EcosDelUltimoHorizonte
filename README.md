# Ecos del Último Horizonte

Proyecto Godot 4.7.2 para tres personas, 20 horas semanales cada una y ocho semanas. Entrega actual: **0.5.0-e09-e10**, campaña con Mara, Horizonte, encargos y tres finales, pendiente de revisión del resultado. Estado autorizado y etapas: [docs/ESTADO.md](docs/ESTADO.md).

## Probar la entrega actual

En GitHub se conserva el proyecto fuente y sus recursos, pruebas y documentación. Las carpetas `.godot/`, `.tools/` y `entregas/` se generan localmente y no se suben. Para preparar otra máquina, consulta [docs/GITHUB.md](docs/GITHUB.md). Los accesos siguientes corresponden a las exportaciones locales.

- `entregas/Ecos-E09-E10.exe`: campaña normal; continúa el guardado existente, migra a schema 2 y conserva una copia previa `.schema1`.
- `entregas/Probar-E09-E10.cmd`: partida aislada nueva desde S13, H1/H3 preparadas; encargos opcionales pendientes.
- `entregas/Probar-Finales.cmd`: partida aislada nueva desde S16, con requisitos preparados para revisar los tres finales; Horizonte sigue pendiente.
- [docs/E09_E10_DISENO.md](docs/E09_E10_DISENO.md): recorrido, reglas, requisitos, costes y recuperación del guardado.
- [docs/evidencias/E09_E10_INFORME.md](docs/evidencias/E09_E10_INFORME.md): pruebas, capturas y límites de la verificación.
- `./tools/verify_final.ps1 -Export -Render`: importa, prueba, captura y exporta con la versión registrada de Godot. Los ejecutables y visores anteriores se conservan como referencia.

E/LT activa Eco; tras obtener H3, mantener conecta Ancla. G/arriba de cruceta alterna mantener/pulsación. F/Y interactúa. J/abajo de cruceta abre el diario y pausa. F8 reduce efectos durante la sesión. Guardián bloquea el frente; H1 rompe la defensa. Devorador se interrumpe con golpes, esquiva o distancia. Mara y Horizonte muestran zonas antes de atacar; tras ganar se elige el final en un estado seguro.

## Uso inicial del paquete (referencia histórica)

1. Leer PLAN_8_SEMANAS.md y docs/ALCANCE_V8.md. La edición de 18 salas es una propuesta de alcance para ese plazo.
2. Crear o elegir una carpeta de proyecto con el equipo. Copiar allí el contenido del paquete. Si ya hay archivos con los mismos nombres, integrarlos sin sobrescribir cambios existentes.
3. Abrir esa carpeta como proyecto local en Codex.
4. Usar el mensaje de PROMPT_INICIO.txt. Comienza por E00 y no inicia instalaciones automáticamente.
5. Tras aceptar E00, pedir E01. Utilizar el mensaje concreto de cada etapa en docs/ETAPAS_Y_PROMPTS.md.
6. Registrar la revisión humana en docs/ESTADO.md. No saltar las pruebas por terminar una generación de código.

## Archivos principales

- PLAN_8_SEMANAS.md: calendario, roles, presupuestos y entregas.
- AGENTS.md: reglas permanentes para Codex en el futuro repositorio.
- docs/ALCANCE_V8.md: especificación ejecutable de la edición breve.
- docs/ETAPAS_Y_PROMPTS.md: dieciséis encargos y criterios de aceptación.
- docs/HERRAMIENTAS_Y_CONFIGURACION.md: instalación propuesta, alternativas y verificación.
- docs/QA_Y_ENTREGA.md: matriz de pruebas y criterio final.
- docs/ESTADO.md: seguimiento inicial, sin etapas falsamente aprobadas.
- docs/FUENTES.md: investigación y fuentes oficiales o primarias.
- docs/referencia/GDD_integral.md: diseño extenso previo; referencia subordinada al alcance V8 para este ciclo.
- docs/referencia/Enemigos_diseno_visual_01.png: referencia conceptual de enemigos.
- plantillas/TAREA.md y plantillas/BUG.md: fichas para trabajo y revisión.
- tool_versions.example.json: datos a completar en E01, no configuración ejecutable.

El proyecto contiene la campaña implementada hasta E10 y el pulido de animaciones V01. E11–E15 permanecen pendientes: interfaz general, sonido, accesibilidad persistente y cierre de QA/entrega. Las instrucciones de publicar o contratar servicios no están incluidas en los permisos de trabajo por defecto.
