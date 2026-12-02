# E03 — Pulso y plataformas Eco, revisión 1

Estado: pendiente de revisión humana. Fecha: 2026-10-24. E02 aceptada por el usuario mediante «Todo funciono, puedes proseguir con la siguiente etapa». Se conserva Godot 4.7.2, GUT 9.7.1 y la configuración MCP existente. Git main sin commit ni remoto; se conservan el índice de E01 y los cambios de E02. E04 no iniciada.

## Implementación

Componente reutilizable scripts/echo_platform.gd: identificador estable, terminal alimentado o personal, volumen configurable y estados DORMANT, WAITING, ACTIVE y WARNING. Colisión y dibujo coinciden. Una consulta física detecta ocupación por actores o sólidos antes de materializar; espera sin cobrar y reintenta mientras el objetivo siga visible y al alcance. Si Nero se aleja o pierde visibilidad se cancela la espera. Salir de la sala limpia plataformas, cola y selección.

scripts/echo_controller.gd selecciona el objetivo visible más próximo a 80 px del centro de Nero, con rayo contra escenario. Un contorno blanco señala el objetivo. No se reactiva ni se cobra un objeto ya activo. Terminales obligatorios alimentados: coste personal cero, sin batería local agotable. Personales: coste 10 al materializar, máximo tres; HUD anticipa el identificador del más antiguo que se sustituirá. La sustitución solo ocurre al confirmar la nueva materialización, sin borrar el anterior durante una espera.

scripts/echo_settings.gd y resources/echo_settings.tres guardan alcance 80 px, duración 5 s, aviso 1 s, coste 10 y límite 3. Las plataformas se vuelven ámbar y muestran barra de tiempo durante el último segundo; desaparecen incluso si Nero está encima. La sala permite recuperar la caída. Pausa detiene física y temporizadores sin reiniciarlos; Escape/Menú reanuda mediante scripts/echo_pause.gd.

scripts/echo_room.gd y scenes/e03_echo.tscn: tres situaciones de ensayo, sin salas de campaña. Primer hueco con dos plataformas alimentadas, cuatro personales para probar reemplazo y terminal cuyo volumen puede ocuparse caminando. Nero usa capa 2 solo en esta sala para distinguir ocupación; escenas y controlador de E02 conservados. project.godot inicia E03 y añade E/LT, Escape/Menú y acciones de ensayo. tools/verify.ps1 exporta Ecos-E03.exe y mantiene los ejecutables anteriores. No hay Ancla, combate, daño ni guardado.

Las ayudas T/Y (alternar energía de ensayo entre 0 y 40), R/Vista (reinicio) y L/X (salir/volver recargando la sala) están rotuladas como ensayo y no son reglas nuevas de recuperación de energía de la campaña. El reinicio y la recarga vuelven a energía cero y estados inactivos. No hay persistencia todavía.

## Pruebas y evidencia

Comando: ./tools/verify.ps1 -Export. Importación, GUT con regresión E01/E02 y exportación Windows. Registro definitivo: E03_final.log. Los tests E03 usan colisiones reales: alcance y terminal gratuito; ocupación sin cobro y cobro único al liberar; cancelación de espera; límite y previsión de reemplazo; rechazo sin energía; aviso y desaparición bajo Nero con recuperación de caída; pausa y reanudación; salida que limpia estados; pared que bloquea visibilidad; cruce completo alimentado con cero energía.

El ejecutable se prueba con --headless -- --e03-smoke: acerca Nero al terminal, activa con cero energía y comprueba la colisión habilitada. Salida esperada E03_EXPORT_ECHO: PASS y código 0. No demuestra por sí sola todo el recorrido. Los tests usan el APPDATA aislado del verificador; no borran partidas reales.

Godot ejecutó gráficamente la sala con -- --e03-capture (salida 0); E03_sala.png procede del viewport real. Se inspeccionó la imagen: instrucciones y siluetas iniciales legibles. No se ejecutó prueba humana del recorrido ni con mando físico. Mapeo LT/Menú presente, pendiente de dispositivo real. MCP no utilizado en esta etapa; no se atribuyen capturas ni controles a ese puente.

## Revisión manual en cinco minutos

1. Ejecutar entregas/Ecos-E03.exe. Movimiento A/D o palanca, salto Espacio/A, esquiva Mayús/B. Acercarse al primer borde hasta ver contorno blanco y pulsar E/LT: energía sigue en cero. Saltar y activar el segundo terminal al acercarse para cruzar. Si cae, vuelve al inicio.
2. Activar y esperar el color ámbar y la barra final. Pausar con Escape/Menú, esperar y reanudar: el tiempo restante continúa sin reiniciarse. Dejar caducar una plataforma bajo los pies; caída recuperable.
3. En los personales, T/Y da 40 de energía de ensayo. Activar cuatro acercándose a cada uno sin esperar cinco segundos: cobran diez, quedan tres y se reemplaza el identificador anticipado en HUD. Con cero energía no se activa un personal.
4. Caminar hasta el interior del terminal de la tercera zona y pulsar E/LT: estado ocupado sin cobro. Alejarse unos 45 px manteniéndose al alcance: materializa automáticamente cuando queda libre. Si se aleja más de 80 px se cancela.
5. Activar Ecos, L/X para salir y volver a la misma sala de ensayo: todo vuelve a inactivo con energía cero. Repetir con mando físico y registrar aceptación o correcciones, nombre y fecha en ESTADO.md.

Pendiente de aceptación humana: lectura del aviso de caducidad en movimiento, comprensión de selección/reemplazo, recorrido y mando físico. No se declara rendimiento medido ni aceptación por parte de B o C. Se detiene antes de E04.

Fuentes técnicas consultadas: [consultas de formas](https://docs.godotengine.org/en/4.4/classes/class_physicsdirectspacestate2d.html), [rayos](https://docs.godotengine.org/en/latest/tutorials/physics/ray-casting.html), [pausa](https://github.com/godotengine/godot-docs/blob/master/tutorials/scripting/pausing_games.rst). API comprobada ejecutándola con el motor fijado en tool_versions.json.

Resultado final: 19/19 tests, 64 aserciones, importación y exportación correctas, E03_EXPORT_ECHO: PASS y proceso terminado con código 0. Sin errores automáticos pendientes conocidos. SHA256 de Ecos-E03.exe: 053500D0E0C0EE27772E29A17C766F6629CE8A88B7CF5F39832DE791C02D00FF.
