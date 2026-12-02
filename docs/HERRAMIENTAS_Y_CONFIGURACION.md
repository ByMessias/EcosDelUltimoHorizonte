# Herramientas y conexión para el equipo

Investigación del 21 de octubre de 2026. Este es un procedimiento para ejecutar en E01, no un registro de instalaciones ya realizadas. Probar primero en una copia de ensayo. Los ejemplos requieren sustituir rutas; no deben pegarse como si esas carpetas ya existieran.

## 1 Decisión técnica

Godot estándar 4.7.2 y plantillas de exportación coincidentes son el candidato inicial. GDScript evita depender de .NET. Compatibility es la elección inicial para este proyecto 2D. Fijar la combinación definitiva solo después de importar, ejecutar, probar y exportar en el equipo principal. [Descarga](https://godotengine.org/download/windows/), [renderizadores](https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html).

Node 24 LTS es la propuesta para estandarizar el puente; una instalación compatible existente puede servir para la prueba. Registrar versión completa y ruta. No actualizar por separado los equipos cada semana. [Ciclo de Node](https://nodejs.org/en/about/previous-releases).

GUT 9.7.1 es candidato para Godot 4.7.x según el repositorio. Fijar tag o commit exacto. La documentación servida en la ruta 9.7.1 conservaba un encabezado 9.6.0 cuando se consultó; verificar el addon real mediante dos pruebas controladas. [Versiones GUT](https://github.com/bitwes/Gut).

## 2 Instalación ordenada

1. Localizar Godot portátil o descargarlo de su fuente oficial. Comprobar versión con el ejecutable real, no solo con el nombre del ZIP.
2. Instalar las plantillas de exportación de la misma versión y crear un perfil Windows Desktop.
3. Confirmar Git, cuenta/repositorio de equipo y acceso de los tres integrantes. No usar una carpeta sincronizada en directo como sustituto de Git.
4. Confirmar Codex y que puede leer y escribir la carpeta asignada. No modificar globalmente todas sus opciones para resolver un único permiso.
5. Confirmar Node y npm. Usar rutas absolutas si el entorno de la aplicación no hereda PATH.
6. Preparar el puente MCP seleccionado en una carpeta de herramientas separada del juego.
7. Añadir GUT al proyecto, conservando su licencia y versión.
8. Instalar Pixelorama y Audacity en el equipo encargado de contenido; no son necesarios para que A ejecute tests.

## 3 Puente recomendado

Usar Coding-Solo como primera prueba. Su repositorio documenta Godot más Node/npm como requisitos y un conjunto de operaciones de ejecución y escenas. La versión observada en package.json es 0.1.1; para reproducibilidad registrar también el commit, ya que una etiqueta de versión en un archivo no demuestra por sí sola qué revisión se instaló. [Repositorio](https://github.com/Coding-Solo/godot-mcp), [manifiesto](https://raw.githubusercontent.com/Coding-Solo/godot-mcp/main/package.json).

Procedimiento propuesto: obtener una copia del repositorio, revisar sus instrucciones y scripts de instalación, seleccionar la revisión, instalar dependencias y construir el servidor. Si existe un lockfile compatible, utilizar la instalación reproducible correspondiente; si no existe, guardar el lockfile producido en la copia de herramientas y registrar esa circunstancia. Confirmar que se generó build/index.js. No copiar dependencias de versiones distintas entre ordenadores.

No es necesario alojar el puente en una nube. El cliente inicia el proceso local. No abrir puertos al exterior ni desactivar protecciones del sistema para esta integración.

## 4 Configuración de Codex

Codex acepta configuración MCP mediante CLI o TOML. Elegir un único ámbito y no reemplazar el archivo completo de configuración. Preferir ámbito del proyecto si el cliente y la política local lo permiten. [Configuración oficial](https://learn.chatgpt.com/docs/extend/mcp?surface=cli).

Ejemplo TOML, únicamente después de reemplazar las rutas por las verificadas:

```toml
[mcp_servers.godot_ecos]
command = 'C:\Program Files\nodejs\node.exe'
args = ['C:\Dev\tools\godot-mcp\build\index.js']

[mcp_servers.godot_ecos.env]
GODOT_PATH = 'C:\Dev\Godot\Godot_v4.7.2-stable_win64.exe'
```

Esas rutas ilustran una distribución posible; no son rutas detectadas. Usar el ejecutable del editor, no la plantilla de exportación. No añadir simultáneamente otra entrada con el mismo puente bajo un nombre distinto.

Alternativa CLI, también con rutas verificadas:

```powershell
$godotExe = 'C:\Dev\Godot\Godot_v4.7.2-stable_win64.exe'
$nodeExe = 'C:\Program Files\nodejs\node.exe'
$mcpEntry = 'C:\Dev\tools\godot-mcp\build\index.js'
codex mcp add godot_ecos --env "GODOT_PATH=$godotExe" -- $nodeExe $mcpEntry
codex mcp list
```

Esta opción añade configuración mediante el cliente; comprobar su ámbito antes de usarla. No ejecutar además la alternativa TOML. Volver a abrir la sesión del proyecto si las herramientas no se actualizan. Listar un servidor no basta: hay que invocar una operación real.

## 5 Prueba de aceptación de la conexión

En una escena de ensayo, solicitar a Codex:

1. Enumerar herramientas MCP disponibles y sus argumentos reales.
2. Consultar versión del motor y confirmar la ruta del proyecto de ensayo.
3. Crear una escena simple con Node2D y un nodo visible; guardar en una ruta de prueba.
4. Abrirla en Godot y verificar el nodo desde el editor.
5. Ejecutar la escena y recoger un mensaje de diagnóstico conocido.
6. Introducir un error controlado en un script de ensayo, comprobar que se detecta y corregirlo.
7. Volver a ejecutar, detener el juego y confirmar que no queda otro proceso de prueba.
8. Registrar nombres de herramientas que realmente funcionaron, versión y limitaciones.

Cada miembro debe confirmar al menos apertura, ejecución y acceso al repositorio. No todos necesitan operar el MCP el primer día.

Si falla: comprobar rutas con espacios, Node, revisión del servidor, esquema de herramienta, proyecto equivocado, cambios sin guardar y permisos concretos. Presupuesto máximo de diagnóstico del puente: cuatro horas del equipo en E01. Después usar la vía directa para que el proyecto avance y conservar el incidente reproducible.

## 6 Control del editor abierto

Si más adelante se necesita operar el estado vivo del editor y el puente inicial resulta insuficiente, AkiraZ1 declara un addon local con servidor Node, probado por su autor en Godot 4.7. Probarlo de forma separada antes de adoptarlo. Funplay ofrece otra aproximación, pero su ficha consultada marca la versión disponible como inestable. No son sustituciones automáticas de igual fiabilidad. [AkiraZ1](https://github.com/AkiraZ1/godot-mcp), [Funplay](https://store.godotengine.org/asset/funplay/funplay-godot-mcp/).

Antes de cualquier escritura por un puente al editor, comprobar que el editor abierto es la copia de trabajo correcta. No dirigir dos agentes al mismo editor. Un checkout distinto no garantiza aislamiento si ambos hablan con el mismo proceso del motor.

## 7 Vía directa de validación

Godot admite importación, ejecución de scripts y exportación por comandos. Preparar scripts del proyecto que usen una ruta validada y devuelvan errores comprensibles. No confundir una importación correcta con una prueba exhaustiva de escenas. [Referencia de comandos](https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html).

Ejemplos de comprobación que A y Codex convertirán en scripts del repositorio:

```powershell
$godotExe = 'C:\RUTA_REAL\Godot.exe'
$projectRoot = 'C:\RUTA_REAL\Ecos'
& $godotExe --version
& $godotExe --headless --path $projectRoot --import
```

Una vez instalado GUT y creados tests reales:

```powershell
& $godotExe --headless --path $projectRoot -s addons/gut/gut_cmdln.gd -gdir=res://tests -ginclude_subdirs -gexit
```

La interfaz de GUT documenta el ejecutor de pruebas y sus opciones. Confirmar que descubre al menos un test, que una aserción falsa hace fallar la ejecución y que los tests pendientes no se contabilizan como aprobados. [GUT CLI](https://gut.readthedocs.io/en/v9.7.1/Command-Line.html).

Después de crear el perfil de exportación exacto y su carpeta de salida:

```powershell
& $godotExe --headless --path $projectRoot --export-release 'Windows Desktop' 'C:\RUTA_REAL\entregas\Ecos.exe'
```

La exportación requiere el perfil y plantillas; A debe comprobarlos, y el nombre del perfil debe coincidir. No ejecutar la última línea esperando que Godot cree cualquier configuración faltante. [Exportación](https://docs.godotengine.org/en/stable/tutorials/export/exporting_projects.html).

Para validar arranque y escenas, crear un test explícito que instancie los recursos necesarios y termine con un código correcto o fallido. No usar una espera arbitraria como prueba de que toda la campaña funciona. El rendimiento y las animaciones necesitan ejecución gráfica.

## 8 Repositorio y automatización mínima

Guardar escenas, scripts, recursos fuente, configuración necesaria y archivos UID correspondientes. Excluir la caché .godot, exportaciones generadas, credenciales y configuración local. Generar metadatos Git desde Godot ayuda a establecer exclusiones y finales de línea adecuados. [Control de versiones en Godot](https://docs.godotengine.org/en/stable/tutorials/best_practices/version_control_systems.html).

Mantener estructura sencilla: scenes, scripts, resources, assets, tests, tools y docs. No introducir un framework propio. Añadir Git LFS solo si el tamaño de binarios lo justifica y los tres equipos pueden descargar los objetos reales.

Al final de E01 existe un script reproducible de importación y exportación; E04 añade pruebas; E06 puede automatizar estos comandos en el repositorio remoto si no consume tiempo de mecánicas. No convertir la instalación de un sistema de integración continua complejo en requisito para producir la primera sala.

## 9 Qué hace Codex y qué revisa una persona

Codex: escribe scripts y escenas, configura datos, ejecuta pruebas y exportaciones, interpreta errores, corrige regresiones y mantiene documentación. Si tiene herramientas gráficas apropiadas puede aportar evidencia visual; comprobarlo, no asumirlo.

Persona: confirma que el recorrido es comprensible, que los controles se sienten bien, que las animaciones se leen, que la narrativa conserva intención y que la versión puede entregarse. La IA puede proponer ajustes; no sustituye la observación de jugadores.

La generación de imágenes sirve para referencias y recursos que se revisan. La animación requiere consistencia de cuadrícula, pivote, tamaño y silueta. No basta con recortar la lámina de enemigos y considerarla un conjunto terminado.

## 10 Costes y cuentas

Motor, herramientas abiertas y puentes tienen sus respectivas licencias; conservarlas en la distribución que corresponda. Codex, alojamiento y servicios externos pueden tener planes o límites según las cuentas del equipo. No se ha fijado una tarifa ni un consumo de tokens garantizado. Registrar gasto real la primera semana y limitar tareas que regeneren archivos sin necesidad.

El plan no requiere una integración propia con la API de OpenAI ni compartir una clave entre integrantes. Cada persona usa su acceso autorizado. No incluir tokens de servicios en prompts, Git o capturas de evidencia.
