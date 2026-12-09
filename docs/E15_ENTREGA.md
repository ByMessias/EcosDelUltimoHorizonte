# E15 · Paquete y entrega

2026-12-08. El usuario solicita continuar después de E14: se acepta RC1 como base para empaquetar. No se inventa una revisión humana por dispositivo. Versión jugable conservada: **0.8.0-rc1**, fuente `bce047153eee57c1efa512d64af2bb13dcb1cfbd`.

No se cambia el código del juego, sus escenas ni su versión. Las fuentes del RC1 son las mismas que se validaron desde copia limpia. E15 añade herramientas de empaquetado y documentación de entrega; su commit posterior no es el commit del ejecutable. Los nuevos nombres figuran en los créditos externos; la pantalla del ejecutable conserva la del RC1.

## Archivos de entrega

`python tools/package_e15.py` genera una carpeta nueva en entregas/E15_0.8.0-rc1_FECHA, sin sobrescribir otra. Dentro se encuentran:

Insumos: entregas/Ecos-RC1.exe y PCK validados, ZIP original de E14 y ZIP de E13 en las rutas de sus informes. Se pueden recuperar de las Releases ya publicadas; el empaquetador verifica sus hashes antes de utilizarlos. No depende de la caché del editor ni de la carpeta temporal de empaquetado anterior. El motor y las plantillas solo hacen falta para reconstruir el juego, no para empaquetar esos binarios existentes.

| Archivo | Uso |
|---|---|
| Ecos-0.8.0-rc1-Windows-E15.zip | Juego sin editor; EXE y PCK, instrucciones, créditos, licencias, notas y ficha de revisión |
| Ecos-Fuentes-0.8.0-rc1-bce0471.zip | git archive exacto del commit del juego, sin cachés, perfiles ni binarios |
| Reversion-0.7.1-Pruebas-Windows.zip | Copia de la entrega anterior, verificada contra su hash registrado |
| ENTREGA_COMPLETA.zip | Los tres ZIP anteriores, documentación y manifiesto de hashes |
| MANIFIESTO.json | Versiones, commits, hashes y tamaños de archivos y contenido interno del juego |
| SHA256SUMS.txt | Huellas de los ZIP; verificar con Get-FileHash -Algorithm SHA256 |
| Documentacion/ | Instalación, reconstrucción, reversión, créditos, pruebas, pendientes y borrador de distribución |

La carpeta y los ZIP permanecen en entregas/, fuera de Git. No incluyen motor, plantillas, cachés, credenciales ni perfiles. El ZIP de fuentes incluye GUT con su licencia, documentación histórica y recursos de producción registrados. No necesita el prototipo original para importar o jugar. Las herramientas históricas de regeneración artística sí pueden necesitar sus fuentes originales.

## Comprobación local

El empaquetador comprueba SHA256 del EXE/PCK contra E14, del ZIP anterior contra E13 y de cada archivo de fuentes contra su blob Git. Revisa rutas, contenido privado conocido, tokens y CRC. Extrae el juego en una carpeta nueva y verifica todos los archivos contra el manifiesto. No se interpreta la presencia de créditos como certificación de permisos artísticos.

Desde el paquete extraído se comprueban menú y guardado, entradas sintéticas y finales con los flags --menu-smoke, --e13-smoke y --final-smoke. APPDATA se aísla bajo .tools. Se abre también el menú con render gráfico y perfil aislado; esto prueba arranque, no una partida humana completa ni otra máquina. Las mediciones y la regresión de E14 se referencian con su versión exacta y no se anuncian como repetidas si no se ejecutan de nuevo.

## Reconstrucción de fuentes

Extraer el ZIP de fuentes y seguir Documentacion/RECONSTRUIR.txt. Mantener Godot 4.7.2 y GUT 9.7.1; confirmar la ruta local del motor en tool_versions.json y preparar las plantillas de la misma versión mediante tools/prepare-templates.ps1. Ejecutar tools/verify_e14.ps1 -Export -Render -Walkthrough. Las rutas de instalación son locales y no demuestran otra configuración probada. No se distribuye un entorno de desarrollo portátil.

## Revisión y distribución

El usuario confirma Madelin Paulino, Jesús Taveras y Oliver Nuñez. No se asignan funciones A/B/C a esas personas. Cada una debe registrar su revisión en E15_REVISION_EQUIPO.txt; una aceptación operativa del usuario no rellena las tres firmas. Quedan pendientes mando físico, segundo ordenador y valoraciones humanas ya registradas en E14.

Se prepara un borrador de página de distribución. No se abre una cuenta, publica una página ni convierte RC1 en versión final automáticamente. La descarga pública RC1 ya autorizada se conserva. La distribución definitiva requiere la decisión del responsable, revisión de materiales y procedencia del arte. E15 queda preparada técnicamente, pendiente de revisión humana; no equivale a declarar completo el acabado del juego.
