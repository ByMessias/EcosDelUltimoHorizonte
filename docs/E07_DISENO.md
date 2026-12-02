# E07 — segundo sector y Ancla

Versión: 0.3.0-e07. Fecha: 2026-10-25. Implementado para revisión humana; E08 no iniciada. Alcance: ficha E07 y docs/ALCANCE_V8.md. Se conserva el arte integrado y el núcleo de movimiento, combate, Ecos y guardado existentes.

## Ancla H3

Se obtiene mediante interacción en S09, con item persistente H3_ANCHOR y segundo hito S09_NODE. El viejo flag E06_DEBUG_H3 no concede la habilidad ni abre sus nuevas puertas.

E/LT sigue activando el pulso. Con H3, mantener la acción durante 0,18 s intenta sostener el Eco activo elegido. G o arriba de cruceta cambia al modo de pulsación: una pulsación activa/conecta y otra suelta, sin exigir mantener. Se guarda la preferencia en anchor_options.cfg, separada de la campaña. Al cambiar modo se libera la conexión anterior.

- Una conexión a la vez; la adquisición reutiliza selección visible y alcance de 80 px del pulso.
- Sostener pausa el consumo de vida del Eco acumulando hasta cinco segundos adicionales por activación. El presupuesto pertenece a esa activación; reconectar no lo reinicia.
- Terminal alimentado: coste cero. Eco personal: 5 RES/s mientras se sostiene, además del coste de pulso existente. Nunca cobra el mantenimiento de un volumen que no llegó a activarse.
- Mantener conexión requiere como máximo 160 px y línea visible. Daño recibido, obstrucción o agotamiento de energía rompen Ancla; el Eco avisa y conserva su colisión durante una salida de 0,5 s, con precisión del paso físico. No permite reconectar durante esa salida.
- Soltar voluntariamente o agotar el presupuesto de extensión devuelve el Eco a su cuenta atrás natural; no borra arbitrariamente su vida base restante. Esta precisión permite que el máximo sea vida base 5 s + extensión 5 s. La salida de seguridad por rotura es una excepción explícita.
- Cambiar de sala limpia conexión, candidatos, Ecos y callbacks de daño. La escena anterior se elimina y no arrastra colisiones a la siguiente. Pausa detiene vida, consumo y extensión.

Los parámetros están en EchoSettings y su recurso existente. AnchorController trabaja sobre EchoController/EchoPlatform; no crea otra versión del sistema de Ecos. La línea de conexión, el círculo, el contador y el aviso ámbar muestran su estado. Un golpe bloqueado por invulnerabilidad no emite el daño recibido que rompe la conexión.

## Salas y persistencia

| Sala | Contenido E07 |
|---|---|
| S07 Barrio de Veya | Veya, encargo inicial y checkpoint. Se puede volver desde el segundo sector. |
| S08 Mercado | Cruce de Eco alimentado y Acechador existente. El marcador de Guardián permanece claramente en prueba para E08. |
| S09 Regulador | Paso alimentado, obtención real de H3 y segundo nodo. |
| S10 Puente | Tres Ecos alimentados, práctica de conexión y consola que reconstruye un puente físico permanente. Ramal hacia S11. |
| S11 Testimonio | Paso alimentado, testimonio para Veya y mejora única +20 PV. |
| S12 Estación | Checkpoint, atajo persistente y puerto que se abre al conectar Ancla alimentada. Acceso posterior a S13. |

Todos los cruces obligatorios son alimentados y tienen soporte físico en ambos extremos. Se probaron desplazamientos y saltos reales de ida/vuelta a Resonancia cero en S08/S09/S10/S11; no se sustituyó esa prueba por teletransportar al jugador al otro lado.

El puente se fija desde suelo seguro, manteniendo la conexión con el último Eco. LYRA_BRIDGE_FIXED añade un cuerpo estático y su dibujo, y se reconstruye desde datos al volver/cargar. La consola no vuelve a añadir cuerpos una vez abierta. Hablar después con Lyra registra LYRA_BRIDGE_REPORTED. El puerto usa S12_PORT_OPEN y queda permanentemente abierto al guardar.

S11_TESTIMONY y S11_VITALITY son únicos. S05 y S11 suman +20 PV cada uno, con máximo 140; repetir interacción o cargar no duplica mejora. Veya admite recoger el testimonio antes de hablar con ella y registra VEYA_MET/VEYA_TESTIMONY_RETURNED. LYRA_LISTA y VEYA_LISTA no se conceden aún: su cierre y las condiciones finales pertenecen a E10.

## Guardado y compatibilidad

Se conserva schema 1 y la misma campaña usada por E06/ARTE-V02: user://campaign_e06_debug.json. Se mantiene ese nombre heredado para no abandonar ni sobrescribir a ciegas partidas existentes. No hace falta migrar el formato: los items y flags nuevos usan los campos y validación existentes. Un checkpoint antiguo de S12 puede regresar a S10 aunque aún no tenga H3 real; no se confunde el marcador antiguo con la habilidad.

E06 queda disponible como escena histórica map_v8.tscn. La escena principal nueva es e07_sector02.tscn y usa resources/sector02.json. La configuración de mapa de la clase base admite esta variante sin alterar las pruebas históricas ni duplicar todas las funciones de sector.

Los marcadores E06_DEBUG_VEYA/H3/BRIDGE/STORY se sustituyen en la variante E07. S13–S18 y Guardián siguen explícitamente en depuración hasta sus etapas. No se implementaron natación, rebobinado, enemigos adicionales, combates de Mara/Horizonte o finales funcionales.

## Cómo revisar

Ejecutar entregas/Probar-E07.cmd para comenzar en S07 con H1 preparada y H3 por obtener. Usa una partida de revisión nueva y aislada; no carga ni reemplaza la campaña normal. El ejecutable Ecos-E07.exe sin argumentos continúa la campaña existente o comienza normalmente en S01.

1. Hablar con Veya y descansar en S07. Cruzar S08 y el paso de S09; obtener H3 con F/Y junto al regulador.
2. Probar E/LT mantenido en un Eco activo. G/↑ cambia a pulsación; comprobar conexión sin mantener y liberación con otra pulsación.
3. En S10 cruzar las tres plataformas. Desde la orilla derecha conectar el último Eco y acercarse a la consola manteniendo Ancla; F/Y fija el puente. Al volver debe ser suelo físico.
4. Entrar al ramal S11, recoger testimonio/mejora y volver a Veya. Si se obtuvo S05, comprobar máximo 140 PV. Visitar a Lyra en el Refugio para informar del puente.
5. En S12 descansar, abrir el atajo, conectar el Eco del puerto y pulsar F/Y. El puerto queda abierto y permite entrar a S13, aún en depuración.
6. Probar daño, distancia, pausa, cambio de sala y continuar con C. Una rotura muestra salida 0,5 s. Verificar que la mejora y el puente permanecen después de cargar.

No se registra una aprobación humana por los tests. Confirmar respuesta, claridad y comodidad con teclado y mando físico; la prueba automatizada de acciones no acredita ese último dispositivo. Los detalles estéticos diferidos permanecen en INCIDENCIAS_VISUALES.md.
