# E01 — entorno mínimo, revisión 1

Estado: pendiente de revisión humana. E00 aceptada explícitamente por el usuario en el mensaje que encarga E01. E02 no iniciada. Fecha: 2026-10-24.

## Herramientas y decisiones

Detectados y ejecutados: Godot estándar 4.7.2.stable.official.ed1daf0bf en C:/Program Files/Godot/Godot_v4.7.2-stable_win64.exe; Git 2.53.0.windows.3; Node 22.14.0 y npm 10.9.2; Codex CLI 0.163.0-alpha.11.2. Se conserva Node existente para la prueba, como permite el procedimiento; no se actualiza a Node 24. También existe un Godot mono en Descargas, no usado.

No había proyecto, Git local, GUT ni plantillas detectables en APPDATA. Se creó proyecto Compatibility y Git local con rama main. No se configuró identidad Git global ni remoto ni acceso del equipo. Sin commit: entrega identificada como E01 revisión 1. Pixelorama y Audacity no se encontraron en PATH; no se afirma que estén ausentes de todo el disco, ni se instalaron porque no son necesarios para estas pruebas.

GUT v9.7.1, commit aeb5d4f3f7f0a6c9b5e178876d6c99b791fda605, descargado del repositorio oficial. Se incorpora addons/gut y su licencia MIT. Plantillas estándar oficiales 4.7.2, archivo verificado contra SHA512-SUMS.txt de la misma publicación; se extraen únicamente Windows x86_64 debug/release y version.txt a .tools/templates. El perfil utiliza rutas relativas a esas plantillas, sin modificar instalaciones globales. Versiones finales de esta prueba registradas en tool_versions.json.

## MCP existente y comprobado

Se conservó sin editar la configuración existente de Codex: servidor godot habilitado, npx @coding-solo/godot-mcp, GODOT_PATH hacia el estándar instalado y DEBUG=true. No se duplicó el servidor. Paquete instalado en caché npm: @coding-solo/godot-mcp 0.1.1; commit de origen no acreditado por el paquete, registrado como desconocido. La configuración usa npx sin versión fija: riesgo de reproducibilidad pendiente de decidir por A antes de cambiar configuración global.

Se enumeraron los esquemas reales. get_godot_version devolvió 4.7.2. get_project_info confirmó C:/Users/ByMessias/Downloads/EcosDelUltimoHorizonte antes de escribir. create_scene, add_node y save_scene crearon scenes/e01_smoke.tscn con Node2D y Label Status. run_project ejecutó con OpenGL Compatibility y produjo E01_READY. get_debug_output recogió la salida; stop_project confirmó detención.

Se añadió temporalmente E01_ERROR_CONTROLADO al script: get_debug_output recogió «Parser Error: Unexpected identifier E01_ERROR_CONTROLADO» en línea 8, aunque su lista errors estaba vacía. Por ello hay que inspeccionar también output. Se detuvo, restauró el archivo y repitió ejecución: E01_READY y sin errores. No queda el fallo en el script. add_node emitió avisos de RID de texto al salir del proceso auxiliar; no se observaron en el arranque corregido del proyecto. launch_editor respondió apertura correcta; inspección visual del árbol por una persona todavía pendiente. No se atribuyen capturas o simulación de mando al MCP.

## Pruebas y alternativa directa

Importación, GUT, exportación y arranque se ejecutan con tools/verify.ps1. GUT descubre dos tests: instancia real de escena con Status y detector de fallo. E01_EXPECT_FAILURE=1 produce una aserción fallida y salida 1; desactivado, 2/2 pasan y salida 0. Los tests finales usan APPDATA aislado bajo .tools/test-profile y no borran datos del usuario. La primera ejecución de GUT usó su carpeta predeterminada antes de establecer aislamiento; no había persistencia del juego ni pruebas de borrado.

Los intentos dentro del sandbox produjeron fallos de escritura temporal e incluso un exportador con salida 0 y ejecutable corrupto. Se solicitó ejecución fuera del sandbox y se verificó explícitamente el arranque. Una ejecución anterior tuvo que detenerse para liberar archivos; las comprobaciones finales deben hacerse secuencialmente. No se desactivó antivirus ni seguridad. La alternativa por archivos/ejecutable queda disponible aunque falle MCP.

Registros: E01_import.log, E01_tests.log, E01_expected_failure.log, E01_export.log, E01_executable.log y E01_verify.log. El fallo intencional es evidencia del detector, no un test aprobado. La ejecución gráfica mediante MCP produjo el mensaje; no equivale a validación visual ni de mando.

## Reproducir y revisar

1. Abrir project.godot con el ejecutable estándar indicado y ejecutar F6 en scenes/e01_smoke.tscn: comprobar el texto y el nodo Status. El editor fue lanzado para este proyecto; guardar cambios humanos antes de futuras ediciones externas.
2. Ejecutar `./tools/verify.ps1 -CheckFailure -Export` en PowerShell con permisos normales de usuario fuera del sandbox de Codex. Para otra ubicación del motor pasar -Godot con ruta absoluta.
3. Si faltan plantillas, descargar Godot_v4.7.2-stable_export_templates.tpz y SHA512-SUMS.txt de la publicación oficial y ejecutar tools/prepare-templates.ps1 -Archive RUTA -Checksums RUTA. No subir .tools ni cachés a Git.
4. Abrir entregas/Ecos-E01.exe fuera del editor. Para humo automático: `./entregas/Ecos-E01.exe --headless -- --e01-smoke`; debe emitir E01_READY y salir 0.
5. B/C deben repetir apertura y ejecución en sus equipos, confirmar acceso al futuro remoto y probar mando disponible. Registrar nombre/fecha antes de aceptar E01. No se implementaron acciones jugables ni controlador de E02.

Fuentes: [Godot CLI](https://docs.godotengine.org/en/latest/tutorials/editor/command_line_tutorial.html), [GUT](https://github.com/bitwes/Gut/tree/v9.7.1), [plantillas oficiales](https://github.com/godotengine/godot/releases/tag/4.7.2-stable). No se actualizaron motor ni dependencias existentes; GUT y plantillas corresponden a los candidatos aceptados para E01.

Resultado final: tools/verify.ps1 -CheckFailure -Export completó importación, detector (1), GUT normal (2/2), exportación y arranque E01_READY con salida 0. Copia de los archivos del índice sin caché inicial: importada y GUT 2/2; repetición fuera del sandbox salida 0. No prueba otro equipo ni acceso remoto. SHA256 del ejecutable: 91BA5AD2FF2BC41594E3BECA8F8BBBCBE969C4002AE052DF3DA584F35506C40C.


Registro definitivo secuencial: E01_final.log. E01_verify.log conserva intentos previos fallidos por temporales y no acredita el resultado final. Arranque gráfico exportado comprobado mediante Start-Process -Wait: salida 0, Compatibility y E01_READY (E01_graphical.log), sin inspección visual humana.
