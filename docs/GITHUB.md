# Proyecto fuente en GitHub

Destino autorizado: repositorio público `ByMessias/EcosDelUltimoHorizonte`. Versión local del juego: 0.9.0-vivo, integración posterior a E15 para revisión humana. La Release pública actual es 0.9.0-vivo; RC1 se conserva como entrega anterior. Se suben escenas, scripts, recursos gráficos y sonoros, datos, GUT con su licencia, pruebas, herramientas y documentación de diseño/verificación.

## Abrir el proyecto en otra máquina

1. Clonar el repositorio público. Para jugar sin editar, usar el ZIP de la Release v0.8.0-rc1. La etiqueta fija la fuente del ejecutable; main puede incluir informes posteriores sin cambios del juego.
2. Instalar la versión de Godot estándar registrada en `tool_versions.json`: 4.7.2, GDScript y Compatibility. No actualizar motor o addons durante el ciclo sin registrar la decisión.
3. Importar `project.godot` desde el gestor de proyectos y esperar la importación de los recursos. F6 ejecuta la escena abierta; F5 abre el menú `scenes/title_screen.tscn`, que inicia la campaña actual.
4. Para verificar con PowerShell, confirmar que `godot_executable` en `tool_versions.json` coincide con la ruta instalada y ejecutar `./tools/verify_living.ps1`. Python estándar se usa para la auditoría; no requiere paquetes adicionales. Las pruebas escriben en un perfil aislado; no usan las partidas normales del jugador.
5. Para exportar Windows, preparar las plantillas de la misma versión siguiendo `docs/HERRAMIENTAS_Y_CONFIGURACION.md`. El preset actual espera `.tools/templates/windows_debug_x86_64.exe` y `windows_release_x86_64.exe`; `tools/prepare-templates.ps1` extrae esas plantillas desde el archivo oficial y comprueba su SHA512.
6. Ejecutar `./tools/verify_living.ps1 -Export -Render -Walkthrough` para probar, capturar y generar `entregas/Ecos-Vivo.exe` y `entregas/Ecos-Vivo.pck`. Ambos archivos deben conservarse juntos. El catálogo se comprueba mediante `tools/audit_alpha.py --check --stage VIVO_V1`; no se regenera el sello para ocultar diferencias.

Para reconstruir el candidato exacto, usar el commit de BUILDINFO.json: `bce047153eee57c1efa512d64af2bb13dcb1cfbd`. `python tools/prepare_clean_candidate.py SHA` prepara una carpeta nueva desde Git; rechaza sobrescribir otra. Copia únicamente las plantillas fijadas y registra los hashes. Ejecutar la verificación desde esa copia; no reutilizar cachés o entregas anteriores. Guía y resultados: [E14_CANDIDATO.md](E14_CANDIDATO.md) y [evidencias/E14_INFORME.md](evidencias/E14_INFORME.md).

Los PNG normalizados necesarios para jugar ya están en `assets/game/`; no hace falta acceder al prototipo original del equipo para importar o ejecutar. `tools/build_team_art.gd` es una herramienta histórica de preparación y sí necesita las fuentes originales para regenerar esos atlas. Su procedencia se documenta en el manifiesto y las guías artísticas.

## Qué se excluye

- `.godot/`: caché y estado del editor; Godot los reconstruye.
- `.tools/`: entornos, plantillas descargadas y perfiles temporales de prueba.
- `entregas/`: ejecutables generados. El binario local supera 100 MB; se mantiene fuera del historial fuente.
- `__pycache__/`, bytecode de Python y registros exploratorios del menú; se conservan los registros finales de verificación.
- Credenciales de exportación, archivos `.env`, claves y configuraciones privadas.
- Partidas y copias locales en la raíz. Las partidas normales viven en `user://` y no forman parte del proyecto fuente.

Los informes y capturas de `docs/evidencias/` se conservan para revisar las etapas. Tener pruebas automáticas aprobadas no sustituye la revisión humana, el mando físico o la medición de rendimiento. El alcance y estado autorizados siguen en `docs/ESTADO.md`.

El repositorio es público por petición expresa del usuario para compartirlo con su amiga. No se añade una licencia pública a los recursos del equipo; los componentes externos conservan sus licencias existentes.

## Actualización 2026-12-06

El usuario solicita actualizar los cambios en GitHub. Se incorpora el trabajo local E11/E12, fuentes de audio, pruebas, capturas e informes. Inicialmente se restauró la privacidad solicitada en el encargo anterior; el usuario indicó expresamente que debe permanecer público para que su amiga pueda descargarlo. Se respeta esa instrucción más reciente y se prepara una Release preliminar v0.7.1-qa con el ZIP jugable. Los binarios no se añaden al historial Git.

Descarga jugable actual: https://github.com/ByMessias/EcosDelUltimoHorizonte/releases/tag/v0.8.0-rc1

La publicación fija finales de línea LF para que una clonación en Windows conserve las huellas del catálogo. Se normaliza texto y el espacio final de dos scripts sin modificar su comportamiento; se actualiza el sello y se comprueba contra los blobs preparados de Git.

Actualización E13: candidata 0.7.1-qa para repetir los problemas reportados. Descarga pública en el mismo repositorio y Release preliminar; no se anuncia una beta final ni se marca E13 aprobada.

## Entrega E15 local · 2026-12-08

Se conservan la Release pública RC1 y su etiqueta exacta. E15 prepara localmente el juego con créditos externos actualizados, fuentes, reversión y borrador de distribución; no crea otra Release ni página externa automáticamente. Archivo de rutas y hashes: [evidencias/E15_paquete.json](evidencias/E15_paquete.json). Los nombres confirmados son Madelin Paulino, Jesús Taveras y Oliver Nuñez; las tres revisiones humanas y procedencia de recursos siguen pendientes.

## Integración local VIVO-V1 · 2026-12-09

Fuente exacta del ejecutable 0.9.0-vivo: e202c1e0d10e69596ce5fb8ec723ca55ffa7c360. Prólogo, economía opcional, voces, parallax y HUD minimalista integrados por encargo. Los informes se registran después sin cambiar el juego. ZIP local, no publicado automáticamente; detalle en [VIVO_V1_INTEGRACION.md](VIVO_V1_INTEGRACION.md) e [informe](evidencias/VIVO_V1_INFORME.md). Para reproducir RC1, usar su etiqueta y sus instrucciones históricas; los comandos actuales de esta página verifican VIVO-V1.

## Publicación autorizada · 2026-12-09

El usuario solicita subir los cambios a GitHub. Se actualiza main y se publica [0.9.0-vivo](https://github.com/ByMessias/EcosDelUltimoHorizonte/releases/tag/v0.9.0-vivo), con el ZIP Windows como adjunto. La etiqueta apunta a e202c1e, fuente exacta del ejecutable; main añade informes posteriores sin cambiar el juego. ZIP de 57.316.880 bytes, digest verificado contra el local. Repositorio público, sin cachés, perfiles o credenciales. Esta autorización sustituye la reserva de publicación automática de los apartados históricos anteriores. Revisión humana del juego pendiente.
