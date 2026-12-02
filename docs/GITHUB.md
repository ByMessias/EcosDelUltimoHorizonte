# Proyecto fuente en GitHub

Destino autorizado: repositorio privado `ByMessias/EcosDelUltimoHorizonte`. Versión del juego: 0.5.0-e09-e10. Se suben escenas, scripts, recursos gráficos, datos, GUT con su licencia, pruebas, herramientas y documentación de diseño/verificación.

## Abrir el proyecto en otra máquina

1. Clonar el repositorio con una cuenta que tenga acceso.
2. Instalar la versión de Godot estándar registrada en `tool_versions.json`: 4.7.2, GDScript y Compatibility. No actualizar motor o addons durante el ciclo sin registrar la decisión.
3. Importar `project.godot` desde el gestor de proyectos y esperar la importación de los recursos. F6 ejecuta la escena abierta; F5 ejecuta la campaña principal `scenes/e09_e10_campaign.tscn`.
4. Para verificar con PowerShell, confirmar que `godot_executable` en `tool_versions.json` coincide con la ruta instalada y ejecutar `./tools/verify_final.ps1`. Las pruebas escriben en un perfil aislado; no usan las partidas normales del jugador.
5. Para exportar Windows, preparar las plantillas de la misma versión siguiendo `docs/HERRAMIENTAS_Y_CONFIGURACION.md`. El preset actual espera `.tools/templates/windows_debug_x86_64.exe` y `windows_release_x86_64.exe`; `tools/prepare-templates.ps1` extrae esas plantillas desde el archivo oficial y comprueba su SHA512.
6. Ejecutar `./tools/verify_final.ps1 -Export -Render` para probar, capturar y generar `entregas/Ecos-E09-E10.exe`.

Los PNG normalizados necesarios para jugar ya están en `assets/game/`; no hace falta acceder al prototipo original del equipo para importar o ejecutar. `tools/build_team_art.gd` es una herramienta histórica de preparación y sí necesita las fuentes originales para regenerar esos atlas. Su procedencia se documenta en el manifiesto y las guías artísticas.

## Qué se excluye

- `.godot/`: caché y estado del editor; Godot los reconstruye.
- `.tools/`: entornos, plantillas descargadas y perfiles temporales de prueba.
- `entregas/`: ejecutables generados. El binario local supera 100 MB; se mantiene fuera del historial fuente.
- Credenciales de exportación, archivos `.env`, claves y configuraciones privadas.
- Partidas y copias locales en la raíz. Las partidas normales viven en `user://` y no forman parte del proyecto fuente.

Los informes y capturas de `docs/evidencias/` se conservan para revisar las etapas. Tener pruebas automáticas aprobadas no sustituye la revisión humana, el mando físico o la medición de rendimiento. El alcance y estado autorizados siguen en `docs/ESTADO.md`.

El repositorio privado permite conservar y compartir el trabajo con las personas autorizadas de GitHub. No se añade una licencia pública a los recursos del equipo; los componentes externos conservan sus licencias existentes.
