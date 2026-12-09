# Ecos del Último Horizonte

Proyecto Godot 4.7.2. **0.9.0-vivo**, integración de las aportaciones del equipo: prólogo, conversaciones progresivas, fragmentos y taller, voces del sistema, puertas, animación y parallax. HUD y diálogos reducidos por petición del usuario. [Guía](docs/VIVO_V1_INTEGRACION.md). En validación para revisión humana; E15/RC1 se conservan como entregas anteriores.

## Probar la entrega actual

Entrega local actual: `entregas/Ecos-Vivo.exe` junto con `Ecos-Vivo.pck`. `entregas/Probar-Vivo.cmd` abre una campaña de prueba nueva aislada en cada arranque. Para comprobar Continuar entre sesiones, usar el EXE normal con una partida de prueba. El ZIP de 0.9.0-vivo se prepara en entregas/Compartir. No se publica automáticamente.

Descarga pública anterior, RC1: [Candidato 0.8.0-rc1 para Windows](https://github.com/ByMessias/EcosDelUltimoHorizonte/releases/tag/v0.8.0-rc1). Extraer el ZIP completo y conservar EXE y PCK juntos.

Esta actualización incorpora la alfa al repositorio público de GitHub por solicitud del usuario. El ZIP jugable se ofrece en Releases; las cachés y los ejecutables sueltos permanecen fuera del historial fuente. Las carpetas `.godot/`, `.tools/` y `entregas/` se generan localmente y no se suben. Para preparar otra máquina, consulta [docs/GITHUB.md](docs/GITHUB.md). Los accesos siguientes corresponden a las exportaciones locales.

- `entregas/Ecos-RC1.exe`: menú normal y campaña compatible, con música y opciones. Requiere `Ecos-RC1.pck` en la misma carpeta.
- `entregas/Probar-RC1.cmd`: menú con partida y ajustes aislados nuevos.
- `entregas/Compartir/Ecos-del-Ultimo-Horizonte-0.8.0-RC1-Windows.zip`: ejecutable y controles para compartir, sin instalar Godot.
- [docs/E09_E10_DISENO.md](docs/E09_E10_DISENO.md): recorrido, reglas, requisitos, costes y recuperación del guardado.
- [docs/evidencias/E09_E10_INFORME.md](docs/evidencias/E09_E10_INFORME.md): pruebas, capturas y límites de la verificación.
- `./tools/verify_e14.ps1 -Export -Render -Walkthrough`: importa, prueba, captura y exporta con la versión registrada de Godot. Los ejecutables y visores anteriores se conservan como referencia.

Candidata de pruebas actual: `entregas/Ecos-RC1.exe` junto con `entregas/Ecos-RC1.pck`. `entregas/Probar-RC1.cmd` abre una partida aislada nueva. Para enviar el juego, usar `entregas/Compartir/Ecos-del-Ultimo-Horizonte-0.8.0-RC1-Windows.zip`. F5 abre `scenes/title_screen.tscn`; el diseño visual del menú se edita en `scenes/ui/game_menu.tscn`. Guía: [docs/E14_CANDIDATO.md](docs/E14_CANDIDATO.md). Verificación actual: `./tools/verify_e14.ps1 -Export -Render -Walkthrough`.

E/LT activa Eco; tras obtener H3, mantener conecta Ancla. G/arriba de cruceta alterna mantener/pulsación. F/Y interactúa. J/abajo de cruceta abre el diario y pausa. Tab/Vista abre el mapa y pausa. Controles → Reasignar cambia teclado/ratón y mando por separado. F8 alterna efectos reducidos con persistencia. Guardián bloquea el frente; H1 rompe la defensa. Devorador se interrumpe con golpes, esquiva o distancia. Mara y Horizonte muestran zonas antes de atacar; tras ganar se elige el final en un estado seguro.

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

El proyecto conserva V8 y la alfa E12 aceptada como base. E13 aceptada como base para continuar; E14 valida el candidato en el equipo disponible. VIVO-V1 sustituye el aplazamiento del banco: incorpora fragmentos y tres mejoras opcionales, dos niveles cada una. Quedan las tres revisiones humanas de E15 y la decisión de distribución definitiva. No se inventan pruebas físicas de mando ni otro ordenador. Las instrucciones de publicar o contratar servicios no están incluidas en los permisos de trabajo por defecto.
