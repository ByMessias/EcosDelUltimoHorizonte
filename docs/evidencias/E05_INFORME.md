# E05 — primer sector v0.1

Fecha: 2026-10-24. Versión: 0.1.0-e05, revisión 1. Estado: pendiente de revisión humana. E04 aceptada por el usuario: «todo funcionando correctamente, puedes proseguir con la siguiente etapa». E06 no iniciada. Git main, sin commit; índice y cambios previos conservados.

## Contenido

Seis escenas con identificadores estables en scenes/sector01/S01.tscn a S06.tscn. resources/sector01.json contiene geometría, puertas, puntos de interacción, enemigos, terminales y textos ajustables. scenes/sector01.tscn y scripts/sector01.gd mantienen a Nero y el progreso entre salas; scripts/sector_room.gd construye y dibuja cada sala. No se crean S07–S18 ni contenido del GDD de 72 salas.

| Sala | Entrega |
|---|---|
| S01 Refugio | Checkpoint S01_CP, Orun y Lyra, conversaciones con pausa y consecuencia guardada, salida al Canal y retorno del atajo cuando esté abierto. |
| S02 Canal | Enseñanza de selección y caducidad; hueco cruzable con dos terminales gratuitos, incluso con energía cero; primer archivo único. |
| S03 Taller | Acechadores, escalones y ramal elevado a S05 con sello de Ruptura; paso principal hacia S04 sin requerir H1. |
| S04 Centinela | Arena, barrido frontal anunciado y recuperación; plataforma Eco opcional gratuita; victoria concede H1 y primer nodo, todos en una transacción guardada. |
| S05 Registro | Ramal opcional con registro para Orun y mejora única de +20 de vida, máximo 120; vuelta al Taller. |
| S06 Compuerta | Barrera rompible con cargado y H1, checkpoint S06_CP, atajo persistente S06–S01 y cierre explícito del fragmento. |

El Centinela tiene 140 de vida, daño 10 y patrones ajustables en scripts/centinel.gd: aproximación lenta, anticipación 0,7 s, barrido 0,16 s y recuperación 1 s. Son valores de ajuste del minijefe, no balance validado por jugadores. Puede vencerse con ataques previos a H1; no exige su propia recompensa. El cargado lo interrumpe. Tras ganar, no reaparece al cambiar de sala, morir o cargar.

H1 habilita romper marcas violetas mediante un ataque cargado, sin coste de energía. scripts/rupture_gate.gd comparte la consulta de ataques: se excluye el propio blanco del rayo de obstrucción, manteniendo bloqueo por paredes ajenas. Las barreras y el atajo leen el progreso persistente. S05 no es obligatoria para acabar el fragmento.

El registro y la mejora se recogen juntos y se guardan una vez. La vida máxima se deriva del objeto persistente y no se incrementa otra vez al cargar. La conversación de Orun reconoce el registro recogido; no se implementa todavía la lógica completa de encargos/finales de E10.

## Presentación y uso

Conjunto visual de referencia creado en código: paneles y suelo modular de cuadrícula de 16 px, tuberías, siluetas de personajes, terminales, puertas y marcas de Ruptura. Sin arte generado o recursos descargados nuevos. Arte provisional rotulado en el HUD; no se declara sprite final ni acabado completo de animación/audio. Los estados de Eco y señales de ataque reutilizan E02–E04.

La interfaz scripts/sector_overlay.gd muestra sala, vida, Resonancia, enseñanza contextual y F/Y cerca de interacciones. Los diálogos detienen juego y temporizadores; F/Y o Esc/Menú cierran. La pausa no avanza el combate. Los controles se enseñan dentro del fragmento para la revisión externa.

Guardado del sector: user://campaign_v01.json y .bak. Es una campaña del fragmento; la partida de ensayo E04 en campaign.json queda intacta y no se migra ni borra. El esquema conserva formato 1 y el validador acepta S01_CP/S06_CP además de los IDs anteriores. La continuación vuelve al checkpoint guardado. La muerte conserva H1, Centinela vencido, objetos y barreras. Los Ecos temporales se limpian al cambiar de sala.

## Comprobación

Comando: ./tools/verify.ps1 -Export. Importa con Godot estándar 4.7.2, ejecuta GUT 9.7.1, exporta entregas/Ecos-E05.exe y ejecuta --headless -- --e05-smoke. Versiones sin cambios. Registro definitivo E05_final.log; E05_preliminar.log documenta un primer intento fallido y no acredita aceptación.

Las pruebas nuevas cubren seis salas y enlaces/IDs, puertas reales, cruce del Canal con energía cero, victoria del Centinela mediante ataques físicos sin H1, entrega persistente, barrera H1 mediante cargado real, ramal superior alcanzable con salto básico, mejora única al cargar, atajo de ida/vuelta, carga y muerte desde S06, conversación pausada, limpieza de Eco y patrón frontal del Centinela.

Se detectó que las claves de hitos insertadas mediante acceso de propiedad no cumplían la validación de claves String del guardado; se sustituyeron por identificadores String explícitos y se añadió regresión de persistencia. El primer ensayo del ejecutable también comprobaba un cambio diferido de sala demasiado pronto; se corrigió la espera. Ambos problemas se resuelven antes de validar la entrega.

El ejecutable automatizado recorre estados del sector, derrota el Centinela, obtiene H1, abre barrera/atajo, carga y comprueba que el minijefe no reaparece; imprime E05_EXPORT_SECTOR: PASS si todo es correcto. No equivale a un recorrido humano sin instrucciones.

Se ejecuta gráficamente -- --e05-capture y se inspeccionan E05_S01.png, E05_S02.png, E05_S04.png y E05_S06.png del viewport real. La inspección inicial descubrió que el fondo dibujado después del jugador ocultaba a Nero; se corrigió el orden de dibujo. La revisión de imágenes no acredita mando físico, diversión, rendimiento ni comprensión de jugadores.

Los tests y las opciones --e05-smoke/--e05-capture fuerzan rutas user://tests/e05_* aisladas; no borran ni corrompen partidas reales. No se modifica configuración MCP ni se atribuyen capturas a ese puente.

## Revisión manual

Abrir entregas/Ecos-E05.exe. A/D o palanca mueve; Espacio/A salta; Mayús/B esquiva; clic/X ataca y mantener carga; Q/RB cura; E/LT activa Eco; F/Y interactúa; C/Vista continúa desde disco; Esc/Menú pausa.

1. S01: descansar y hablar con Orun/Lyra. Ir al Canal y usar los dos terminales para cruzar. Visitar el archivo.
2. S03: superar Acechadores y observar el sello del ramal superior. Continuar por abajo a S04.
3. S04: vencer al Centinela con ataques disponibles; verificar mensaje de H1. Repetir visita tras cargar: no debe reaparecer.
4. S06: romper la marca con cargado, descansar y abrir el atajo. En S01 volver a usarlo; C/Vista carga S06 y conserva aperturas.
5. Volver a S03 con H1, subir al ramal, romper su sello y entrar en S05. Recoger registro/mejora, comprobar 120 de vida máxima al cargar y reconocimiento de Orun. No se duplica la mejora.

Probar también muerte y energía cero, teclado y mando físico. Los criterios humanos de respuesta, comprensión y recorrido exportado permanecen pendientes.

## Prueba externa y revisión de alcance

E05_PRUEBA_EXTERNA.md está preparada, sin resultados inventados. B y una persona nueva deben registrar acciones, tiempos, dudas y ayuda, además de incidencias reproducibles. No se ha enviado invitación ni mensaje a nadie. E05 no puede darse por aceptada solo porque pasen tests.

Presupuesto E05: A 12 h, B 10 h, C 8 h; total 30 h. Horas humanas reales: todavía no registradas. Tiempo de primera partida y dificultad: sin medir. No se presume duración de 10–15 minutos ni se contabilizan llamadas a Codex como horas humanas. Las 18 salas siguen siendo el alcance aceptado; esta entrega no autoriza E06 ni recorta/amplía campaña.

La revisión debe contrastar duración observada, comprensión del Eco, carga de arte/animación restante y horas reales con el plan. Si el fragmento no se entiende, corregirlo antes de ampliar. La posible reducción a 12 salas sigue siendo una decisión humana del plan, no una acción realizada.

## Archivos

Nuevos: resources/sector01.json; scenes/sector01.tscn y seis escenas; scripts/sector01.gd, sector_room.gd, sector_overlay.gd, centinel.gd y rupture_gate.gd; tests/test_e05.gd; evidencias e instrucciones de prueba. Modificados: save_store.gd (checkpoints), nero_combat.gd (rayo), test_e04_save.gd (regresión de flags), project.godot, tools/verify.ps1, tool_versions.json y ESTADO.md. UIDs generados por Godot incluidos como fuentes necesarias.

Fuentes consultadas: [cambio manual de escenas Godot 4.7](https://docs.godotengine.org/en/4.7/tutorials/scripting/change_scenes_manually.html). No hay dependencias nuevas.

Resultado final: importación sin errores, 47/47 tests y 275 aserciones; exportación y prueba E05_EXPORT_SECTOR: PASS con salida 0. Sin fallos automáticos pendientes conocidos. SHA256 de Ecos-E05.exe: 4EA5E0E7F6F7325B16B9CECA711F6D0CC7D5691FC2C686AD6951B91C450F26A1.
