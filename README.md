# Ecos del Último Horizonte

Proyecto Godot 4.7.2. **0.9.0-vivo**, integración de las aportaciones del equipo: prólogo, conversaciones progresivas, fragmentos y taller, voces del sistema, puertas, animación y parallax. HUD y diálogos reducidos por petición del usuario. [Guía](docs/VIVO_V1_INTEGRACION.md). Preparada para revisión humana; E15/RC1 se conservan como entregas anteriores.

## Probar la entrega actual

[**Descargar 0.9.0-vivo para Windows, sin Godot**](https://github.com/ByMessias/EcosDelUltimoHorizonte/releases/download/v0.9.0-vivo/Ecos-del-Ultimo-Horizonte-0.9.0-Vivo-Windows.zip). Extraer toda la carpeta y conservar EXE/PCK juntos.

- `entregas/Ecos-Vivo.exe` con `Ecos-Vivo.pck`: versión local 0.9.0-vivo, compatible con la campaña anterior.
- `entregas/Probar-Vivo.cmd`: perfil nuevo aislado en cada arranque, útil para ver el prólogo sin reemplazar la campaña normal.
- [ZIP Windows local](entregas/Compartir/Ecos-del-Ultimo-Horizonte-0.9.0-Vivo-Windows.zip): extraer toda la carpeta y conservar EXE/PCK juntos.
- [Guía de integración](docs/VIVO_V1_INTEGRACION.md), [informe técnico](docs/evidencias/VIVO_V1_INFORME.md), [hashes](docs/evidencias/VIVO_V1_release.json) y [ficha de revisión](docs/evidencias/VIVO_V1_REVISION.txt).
- `./tools/verify_living.ps1 -Export -Render -Walkthrough`: importa, prueba, recorre, captura y exporta la versión actual con herramientas fijadas.

F5 en Godot abre el menú. Nueva partida confirma antes de sustituir una campaña y conserva copia anterior. El prólogo se reproduce por campaña nueva; se puede omitir. Continuar conserva su estado. El lanzador aislado empieza de cero cada vez: para comprobar guardado entre sesiones se usa el EXE normal con una partida de prueba y copia previa de datos.

F/Y o Enter/A completa y avanza conversaciones; Esc cierra. Durante una conversación con Orun, Taller o Tab/Vista abre las mejoras opcionales. Fragmentos y compras son persistentes; no se duplican al repetir enemigos. Voces del sistema en español opcionales, con volumen propio y subtítulos. HUD reducido, puertas legibles y fondos con profundidad; efectos reducidos en Opciones/F8.

A/D: mover; Espacio: saltar; Mayús: esquivar; clic: atacar/cargar; E/LT: Eco/Ancla; F/Y: interactuar; Q/RB: curar; G/↑: modo Ancla; Tab/Vista: mapa; J/↓: diario; C: cargar checkpoint. Controles reasignables desde el menú. Los requisitos de progreso se mantienen; las compras no son obligatorias.

Descarga pública anterior: [RC1 0.8.0](https://github.com/ByMessias/EcosDelUltimoHorizonte/releases/tag/v0.8.0-rc1). La integración 0.9.0 está publicada como [Release preliminar](https://github.com/ByMessias/EcosDelUltimoHorizonte/releases/tag/v0.9.0-vivo) por petición expresa del usuario. E15 y sus paquetes anteriores se conservan. Fuentes actuales en el repositorio de trabajo; cachés, perfiles y binarios permanecen fuera del historial Git. [Configuración y reconstrucción](docs/GITHUB.md).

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
