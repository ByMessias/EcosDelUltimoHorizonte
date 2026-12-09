# VIVO-V1 · Integración y HUD minimalista

2026-12-09. Versión 0.9.0-vivo preparada para revisión humana. Fuente exacta del ejecutable: `e202c1e0d10e69596ce5fb8ec723ca55ffa7c360`. Las evidencias se registran en un commit posterior sin cambiar el juego. Al cerrar la implementación no se publicó una Release nueva ni se aprobó E15 en nombre de los tres integrantes. La publicación autorizada posterior se registra al final.

## Resultado y alcance

Se integran los elementos solicitados: prólogo/despertar por campaña con omisión y recuperación, conversaciones progresivas, recolección de fragmentos y taller, presentación de tres enemigos, puertas con estados, voces sintéticas y parallax. La petición posterior de reducir la interfaz se incorpora al mismo encargo. Guía: ../VIVO_V1_INTEGRACION.md.

La idea y las capas originales proceden del proyecto del equipo. El guion de enlace de los dos años, la economía adaptada a V8, su persistencia y los componentes nuevos son adaptación de esta integración. Se conserva el original ecos-prueba-1. No se importan sus errores ni la ausencia de guardado en disco.

Se mantienen 18 salas, tres arquetipos comunes, accesos y tres finales. La compra deja de estar pospuesta por instrucción expresa del usuario. No se añaden regiones o movimientos excluidos. Hay 14 fuentes únicas, 45 fragmentos y tres mejoras de dos niveles; todos los requisitos obligatorios siguen sin precio. El recorrido automático acaba sin compras.

## Interfaz revisada

Se eliminan las franjas permanentes de ancho completo. Vida/Resonancia ocupan una esquina, con barras de 54×2,5 y cifras pequeñas. El objetivo es una línea; la sala desaparece después de 3,5 segundos. Los avisos son contextuales y los de bloqueo/recogida duran cinco segundos. Las instrucciones completas siguen en diario/controles.

Las conversaciones y archivos usan una tarjeta de 272×55, aproximadamente 26 % del lienzo lógico, con tres líneas y páginas cortas; no oscurecen el resto del escenario. No hay botones grandes para avanzar. F/Y, Enter/A o clic avanzan; Esc cierra; Taller tiene enlace pequeño y acceso por Tab/Vista durante la conversación con Orun. Se oculta el HUD mientras habla un personaje. Mapas, compra, diario y decisiones son pantallas abiertas explícitamente.

Se inspeccionaron las capturas definitivas de diálogo, puertas, HUD, enemigos, taller y prólogo. Se corrigieron el panel inicial demasiado grande, una etiqueta duplicada de puerta y un píxel de margen inferior detectado por la regresión. La valoración estética definitiva corresponde al usuario.

## Verificación ejecutada

| Comprobación | Resultado | Evidencia |
|---|---|---|
| Importación | Sin errores relevantes | VIVO_V1_import.log |
| GUT completo | 154/154; 1.783 aserciones; 21 scripts; 120,783 s | VIVO_V1_tests.log |
| Auditoría y pruebas con datos inválidos | PASS; 209 archivos; 18 salas; 20 WAV; 6/6 pruebas | VIVO_V1_catalogo.log / audit_tests.log / auditoria.json |
| Fuente contra Git | Los 209 archivos de ejecución coinciden con el commit indicado | contenido_bloqueado.json y BUILDINFO del paquete |
| Recorrido físico | 128 comprobaciones; 14744 pasos; velocidad 150; tres finales y regreso/carga | VIVO_V1_recorrido.log/json |
| Render real | Diez vistas preparadas, sin errores | VIVO_V1_render.log/json y PNG |
| Voces españolas | Microsoft Sabina y Microsoft Raul disponibles; TTS indicó generación activa | render.json; sonda de voz local |
| Exportación | EXE estándar + PCK | VIVO_V1_export.log |
| Menú, campaña, entradas, finales e integración en EXE | Cinco comprobaciones PASS | executable / campaign_executable / input_executable / finales / living_executable.log |
| ZIP extraído | Prólogo, fragmentos, compra/carga y arranque PASS tanto headless como gráfico | VIVO_V1_zip.log / zip_grafico.log |
| Rendimiento nativo | 18 casos gráficos completados, resoluciones reales verificadas | VIVO_V1_performance.json/log |
| Memoria Windows | 724 muestras, proceso candidato verificado | VIVO_V1_memory.json |

Comando principal: `./tools/verify_living.ps1 -Export -Render -Walkthrough`. Catálogo propio: `python tools/audit_alpha.py --freeze --stage VIVO_V1`, seguido de --check. Se conservan los sellos E12–E14. Flag del ejecutable: `-- --living-smoke`. Empaquetado: `python tools/package_living.py`.

Se añadieron 13 pruebas de comportamiento para recogida real por proximidad, duplicados, compras y fallo de escritura, carga antigua, snapshots de finales, prólogo pendiente y omisión, nueva campaña antes de transición, diálogo y límites de UI/parallax. Los ensayos de entrada usan eventos sintéticos sin acumulación para controlar su entrega; se adaptaron los casos de Escape al controlador compacto. No se omitieron las pruebas de daño, guardado o finales.

Todos los datos de prueba están bajo user://tests y APPDATA aislado en .tools. No se borran partidas reales. Las capturas inmovilizan actores y preparan fondos/saldos; no se presentan como una partida humana ni economía obtenida legítimamente. El piloto usa escala temporal 4 con 240 ticks y pasos equivalentes a 1/60 s; no mide duración humana o dificultad.

## Rendimiento del ejecutable final

Equipo: 13th Gen Intel(R) Core(TM) i7-13700HX, NVIDIA GeForce RTX 4070 Laptop GPU, Windows 10.0.26300, Godot 4.7.2 Compatibility. Mismo ensayo de seis salas por configuración que E14: 960×540 y 1920×1080 sin límite, y 960×540 a 60 FPS con movimiento reducido. Un segundo de calentamiento y tres de muestra, VSync desactivado solo durante la medición, escala temporal 1 y física 60. IA, audio y FX activos; jefes preparados en fase 2; actor inmóvil e invulnerable. Se excluyen cargas/transiciones.

Modo limitado: medias entre 60.01 y 60.01 FPS; peor p95 17.100 ms. Fotogramas >33,333 ms en las muestras: 0. Pico residente del proceso 224.77 MiB; pico privado observado 357.37 MiB. El muestreador arrancó antes y verificó el PID del ejecutable, con intervalos aproximados de 100 ms.

Los resultados describen este equipo y escenas preparadas. No establecen requisitos mínimos, ausencia de fugas o rendimiento de otro ordenador. No se mide VRAM ni tiempo GPU. TIME_PROCESS del motor no sustituye al intervalo real entre frames. La base lógica es 320×180 y canvas_items rasteriza a la ventana. El nombre histórico --e14-perf identifica la herramienta reutilizada; esta evidencia corresponde al ejecutable 0.9.0-vivo con UI reducida.

## Archivos y entrega

Cambios principales: scripts/living (economía, pickup, voz, apertura, parallax y prueba nativa), final_campaign/finale_progress/finale_overlay, UI de menú y objetivo, sector_overlay, presentación de HUD/salas/enemigos y señales de muerte. Datos en resources/living, IDs estables de enemigos y texto inicial; doce PNG originales de parallax, WAV propio y procedencia. Herramientas y pruebas nuevas, guía/alcance/estado y créditos actualizados. No se actualizan motor, addons o dependencias.

Ejecutable: entregas/Ecos-Vivo.exe con Ecos-Vivo.pck. ZIP: entregas/Compartir/Ecos-del-Ultimo-Horizonte-0.9.0-Vivo-Windows.zip, 57,316,880 bytes. Hashes, fuente y estado en VIVO_V1_release.json; BUILDINFO dentro del ZIP. El EXE conserva el hash de la plantilla estándar de Windows; el juego actualizado está en el PCK. Se mantienen las entregas anteriores y no se mezclan binarios entre versiones.

## Revisión manual y pendientes

1. Probar-Vivo.cmd abre un perfil nuevo aislado cada vez. Permite ver el prólogo sin sustituir la campaña normal; por ser nuevo, lo muestra en cada arranque del lanzador.
2. Para comprobar Continuar entre sesiones, usar el EXE normal con una partida de prueba y copia previa de datos. Terminar u omitir el prólogo y volver a entrar. Probar también salir antes de terminar.
3. Hablar con Orun, avanzar/completar/cerrar páginas y abrir Taller por enlace o Tab/Vista. Recoger fragmentos en S02 o combatiendo en S03; comprar cuando alcance el saldo, morir/cargar y revisar que no se duplican.
4. Mirar barras, objetivo y avisos en movimiento; alternar F8/opciones de efectos reducidos. Escuchar voces, cambiar volumen y desactivarlas. Comparar anticipación/ataque y lectura de las puertas.

No se identificaron críticas o altas en los casos finales ejecutados. Pendientes reales: valoración humana de tamaño/contraste, ritmo y voz sintética, equilibrio de mejoras, detalles visuales previos por concretar, mando físico y segundo ordenador no disponibles, permisos/funciones individuales del arte del equipo. La sonda confirma síntesis activa, no calidad actoral ni escucha humana certificada. Usar VIVO_V1_REVISION.txt. No se declara revisión final del equipo ni juego terminado automáticamente.

## Publicación posterior autorizada

2026-12-09: el usuario solicita subir los cambios a GitHub. Código, documentación y evidencias subidos a main; ZIP probado adjunto a la Release preliminar v0.9.0-vivo. La etiqueta fija la fuente e202c1e; el digest del adjunto coincide con VIVO_V1_release.json. Detalle público en VIVO_V1_GITHUB.json. No cambia el juego ni la revisión humana pendiente.
