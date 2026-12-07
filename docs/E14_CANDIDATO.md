# E14 · Candidato 0.8.0-rc1

Encargo: continuar después de la 0.7.1. El usuario acepta esa base para avanzar; no se inventa una nueva partida humana ni una prueba física de mando. Confirma que por ahora solo está disponible este ordenador. E14 queda pendiente de revisión humana; E15 no se inicia automáticamente.

## Producto que se valida

Misma campaña V8 que la 0.7.1: 18 salas, tres sectores, objetivos visibles, puerto S12→S13 corregido, movimiento a 150 px/s, encuentros resueltos de forma persistente y tres finales. No se implementa el banco de mejoras pospuesto ni se añaden enemigos, regiones o recursos de progreso.

La versión cambia a 0.8.0-rc1. El menú lee la versión real del proyecto en lugar de conservar una etiqueta antigua. Se añaden herramientas de reconstrucción y medición que solo se activan con flags de ensayo; el recorrido normal no cambia.

## Fuente exacta y reconstrucción

1. Registrar un commit de candidato, con el sello E14 y las versiones fijadas. Conservar su SHA aunque después se añadan informes.
2. Ejecutar `python tools/prepare_clean_candidate.py SHA`. Extrae únicamente lo registrado por Git, sin .godot, perfiles .tools ni entregas antiguas. Rechaza sobrescribir una copia existente.
3. Copiar solamente las plantillas fijadas; registrar SHA256 de motor, plantillas y archivo de fuente. No actualizar herramientas ni regenerar arte.
4. Desde la copia, ejecutar `tools/verify_e14.ps1 -Export -Render -Walkthrough`. Importa desde cero, ejecuta regresión y auditoría, recorre la campaña y exporta. Comprueba menú, entradas, campaña y finales en el ejecutable.
5. Medir el ejecutable de esa copia. Copiar resultados y artefactos a la entrega, registrando hashes. Los informes posteriores no cambian el commit del que se construyó el candidato.

La comprobación es de reconstrucción funcional desde fuente limpia. La identidad de binarios de dos equipos diferentes no se promete sin comparar sus resultados. Los avisos, partidas y preferencias de pruebas permanecen separados de la campaña normal.

## Medición gráfica

Flag de ensayo: `-- --e14-perf --e14-perf-output=RUTA_ABSOLUTA_JSON`. Requiere ejecución gráfica real, no headless. Perfil ajustable en resources/performance_profile.json: Refugio, Taller, Mercado, Testimonio y dos jefes en fase 2; 960×540 y 1920×1080 sin límite, y 960×540 a 60 FPS con movimiento reducido. Un segundo de calentamiento y tres de muestra por caso. VSync se desactiva solo en el proceso de medición.

Son escenas preparadas con IA, audio y efectos periódicos. El daño se suspende para evitar muerte y cambio de sala durante la muestra. No equivalen a una partida humana ni a un récord de dificultad. Se registran tiempos reales entre fotogramas y percentiles, monitores del motor, resolución solicitada y real, GPU, CPU y versiones. El monitor de memoria estática de Godot no está disponible en release: el muestreador externo usa los contadores del proceso de Windows y verifica que el PID corresponde al candidato.

No se miden GPU frametimes ni se simula un segundo equipo cambiando la resolución. Los resultados describen únicamente este equipo y este ensayo. Documentación consultada: [Performance 4.7](https://docs.godotengine.org/en/4.7/classes/class_performance.html), [RenderingServer 4.7](https://docs.godotengine.org/en/4.7/classes/class_renderingserver.html), [DisplayServer 4.7](https://docs.godotengine.org/en/4.7/classes/class_displayserver.html).

## Aceptación y límites

Se requieren importación y exportación desde la copia limpia, pruebas críticas correctas, ejecución nativa del paquete y mediciones registradas. Si aparece un fallo crítico o alto se corrige y se repiten los casos afectados antes de entregar el candidato.

El usuario indica que no hay otro equipo ni mando disponibles. Esas comprobaciones quedan como pendientes reales y no como aprobadas. La valoración subjetiva de música, comodidad y presentación también corresponde a personas. Se mantendrá un formulario de revisión y se indicarán los resultados técnicos concretos en docs/evidencias/E14_INFORME.md al terminar.

## Resultado técnico registrado

Candidato construido desde `bce047153eee57c1efa512d64af2bb13dcb1cfbd`. Importación limpia, 141 pruebas, 1.675 aserciones, seis pruebas de auditoría, recorrido automático de 128 comprobaciones con tres finales y cuatro comprobaciones del ejecutable correctos. Dieciocho casos gráficos medidos en el equipo disponible y paquete extraído comprobado. Los informes posteriores no cambian el juego ni el commit del binario.

Consultar [informe](evidencias/E14_INFORME.md), [matriz QA](evidencias/E14_QA.md), [formulario](evidencias/E14_FORMULARIO.txt) y [hashes de entrega](evidencias/E14_release.json). E14 queda preparada para revisión humana. E15 requiere continuar después de esa revisión; no se inicia aquí.
