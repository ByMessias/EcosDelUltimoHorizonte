# E15 · Entrega preparada para revisión

2026-12-08. El usuario acepta E14 como base para continuar. E15 empaquetada y comprobada técnicamente; las tres revisiones finales siguen pendientes. No se afirma aceptación final del juego ni una nueva prueba humana.

## Resultado

Se conserva **0.8.0-rc1**, fuente del juego `bce047153eee57c1efa512d64af2bb13dcb1cfbd`, sin cambios de código, escenas, motor, addons o datos jugables. Herramienta y documentación de empaquetado fijadas en `d274b08d36eba748532cd14156c9767aabe1cf86`; este commit no es la fuente del ejecutable. El informe se registra después.

El usuario confirma los nombres Madelin Paulino, Jesús Taveras y Oliver Nuñez. Se incorporan a docs/CREDITOS_CONTENIDO.md y CREDITOS.txt del paquete. No se atribuyen funciones individuales ni permisos de recursos no especificados. El menú del ejecutable RC1 conserva sus créditos anteriores; cambiarlo requeriría otro binario y repetir las comprobaciones afectadas.

## Archivos entregados

Carpeta: `entregas/E15_0.8.0-rc1_20261208_211658/`.

| Archivo | Tamaño | Contenido |
|---|---:|---|
| Ecos-0.8.0-rc1-Windows-E15.zip | 49.363.211 bytes | EXE + PCK, instrucciones, créditos/licencias, ficha de revisión, pendientes y BUILDINFO |
| Ecos-Fuentes-0.8.0-rc1-bce0471.zip | 105.012.458 bytes | Archivo Git exacto del juego validado, incluida documentación histórica y GUT/licencia |
| Reversion-0.7.1-Pruebas-Windows.zip | 49.353.583 bytes | Copia anterior íntegra; restauración manual y conservación de datos documentadas |
| ENTREGA_COMPLETA.zip | 203.884.442 bytes | Tres ZIP anteriores, documentación y manifiesto |

MANIFIESTO.json conserva hashes y tamaños de los archivos y de las diez entradas internas del paquete jugable. SHA256SUMS.txt verifica los tres ZIP y el manifiesto; SHA256_ENTREGA_COMPLETA.txt verifica el ZIP exterior. Las huellas de los cuatro artefactos y rutas se conservan también en E15_paquete.json.

Se incluyen una guía de reconstrucción, instrucciones de instalación/reversión, resultados y límites E14, créditos, licencias completas del motor, pendientes, revisión por los tres integrantes y borrador de distribución. La copia de fuentes es idéntica a la de E14: no contiene herramientas E15 posteriores. Para reconstruir el juego basta esa fuente, motor y plantillas fijados. Para regenerar la entrega E15 se usa tools/package_e15.py desde la revisión de empaquetado, con los insumos descritos en ../E15_ENTREGA.md.

Archivos cambiados en E15: tools/package_e15.py; docs/CREDITOS_CONTENIDO.md, E15_ENTREGA.md, E15_DISTRIBUCION_BORRADOR.md, ESTADO.md, GITHUB.md, README.md; evidencias E15 de paquete, revisión y ejecución. Binarios, cachés y perfiles permanecen fuera de Git. Se conserva la distribución RC1 ya publicada; no se crea una nueva Release ni página externa en E15.

## Verificación ejecutada

| Comprobación | Resultado | Evidencia |
|---|---|---|
| EXE/PCK contra E14 | SHA256 y tamaño idénticos | E15_paquete.json / BUILDINFO.json |
| Fuente exacta | SHA256 del archivo coincide con E14; 1.117 archivos contrastados byte a byte contra Git | E15_paquete.json / RECONSTRUCCION_E14.json |
| Reversión contra E13 | SHA256 idéntico al ZIP anterior | E15_paquete.json |
| Archivos ZIP | CRC correcto en los tres ZIP y el exterior; rutas, duplicados, archivos privados conocidos y patrones de tokens comprobados | E15_paquete.json; tools/package_e15.py |
| Extracción | Diez archivos coinciden con sus hashes antes de comprimir | MANIFIESTO.json |
| Menú y conservación nativa | MENU_EXPORT: PASS | E15_menu.log |
| Entradas sintéticas nativas | E13_EXPORT: PASS | E15_entradas.log |
| Finales nativos | E09_E10_EXPORT: PASS | E15_finales.log |
| Arranque gráfico sin editor | MENU_EXPORT: PASS, OpenGL real | E15_menu_grafico.log |

Comando de empaquetado: `python tools/package_e15.py`. Se generó una primera copia para revisar instrucciones; se corrigió que los nombres figuraran como pendientes y se generó la entrega definitiva indicada arriba. Ambas carpetas se conservan, sin sobrescrituras. Usar la ruta de E15_paquete.json para identificar el resultado definitivo.

Pruebas de ejecutable: desde el juego extraído, `EXE --headless --quit-after 900 -- --menu-smoke`, `--e13-smoke` y `--final-smoke`; después `EXE --quit-after 900 -- --menu-smoke` con render real. Se exigieron salida cero, marcador PASS y ausencia de SCRIPT ERROR/ERROR en cada log. APPDATA aislado bajo .tools/e15_native_profile; los flags escriben en user://tests. No se borraron partidas normales ni se alteraron políticas de Windows. Los logs se normalizan a LF sin códigos ANSI ni espacios finales.

No se repiten importación, 141 pruebas GUT, recorrido ni medición de rendimiento porque el ejecutable y PCK son idénticos a los de E14. Esos resultados se referencian en E14_INFORME.md con su fuente exacta. Las ejecuciones actuales prueban el empaquetado, no una segunda instalación de Godot, un segundo ordenador, escucha subjetiva ni control físico de mando. Tampoco se ejecutó una restauración sobre una partida real; la reversión está conservada y sus instrucciones requieren copia previa de datos.

## Revisión manual en cinco minutos

1. Extraer el ZIP Windows E15 completo en una carpeta nueva. Abrir el EXE sin Godot; comprobar versión 0.8.0-rc1, controles y volumen.
2. Usar el lanzador aislado para una partida de prueba y comprobar propósito inicial, movimiento, mapa, diario y pausa. Cada ejecución de ese lanzador usa perfil nuevo.
3. Para comprobar Continuar entre arranques, cerrar y abrir el EXE normal con una partida de prueba elegida conscientemente. Conservar copia de los datos antes de cambiar versión. No borrar la campaña real para probar.
4. Abrir CREDITOS.txt, comprobar los tres nombres y registrar observaciones en REVISION_EQUIPO.txt. Revisar SHA256SUMS si se ha trasladado la entrega.

La revisión completa requiere además una partida humana de principio a fin, valoración de dificultad y presentación, tres desenlaces desde estados válidos y las tres revisiones del equipo. Los cinco minutos anteriores solo son una comprobación inicial.

## Pendientes reales

No se encontraron críticas o altas en los casos ejecutados. Permanecen sin aceptación humana final la orientación, velocidad, dificultad, mezcla y comodidad visual; el pulido visual diferido no se cierra sin ejemplos y revisión. Mando físico y otro ordenador no disponibles. Falta asignar funciones individuales y documentar autoría/permisos de recursos aportados. Los tres integrantes deben registrar su revisión; no se rellenan firmas en su nombre. El banco de mejoras sigue pospuesto.

El borrador de distribución no se publica automáticamente. La edición sigue siendo RC1, no 1.0. E15 queda **preparada para revisión humana**. No hay una etapa siguiente automática ni una declaración de juego completamente terminado por superar las pruebas técnicas.
