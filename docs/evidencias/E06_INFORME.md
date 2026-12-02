# E06 — mapa completo provisional

Fecha: 2026-10-24. Versión 0.2.0-e06-gray, revisión 1. Pendiente de revisión humana. El usuario acepta E05: «vale hice la prueba y todo funciono, sigue con siguiente parte». Se registra ese resultado comunicado, sin inventar participante externo, tiempos, mando usado ni observaciones detalladas. E07 no iniciada.

## Entrega y alcance

Registro activo resources/map_v8_gray.json: exactamente S01–S18, con escenas en scenes/map_v8 y raíz scenes/map_v8.tscn. Conserva S01–S06 y añade geometría gris de S07–S18; no produce su acabado. Las escenas E05 siguen disponibles y sus datos originales no se amplían a 18, conservando sus pruebas de seis salas.

scripts/map_v8.gd reutiliza el controlador del primer sector. sector01.gd recibe rutas de datos/escenas y registro de checkpoints configurables; mantiene sus valores originales por defecto. sector_room.gd reutiliza colisiones, módulos, Ecos y dibujo; las nuevas salas tienen colores grises y marcadores. sector_overlay.gd muestra la versión del escenario para distinguir E05 de E06.

Ruta principal: S01–S02–S03–S04–S06–S07–S08–S09–S10–S12–S13–S14–S15–S16–S17–S18. Ramales S03–S05 y S10–S11, con retorno. La arena real de Centinela conserva su bloqueo durante el encuentro; las arenas posteriores se sustituyen por marcadores y no simulan combates.

Seis checkpoints: S01, S06, S07, S12, S16 y S18. Atajos persistentes: S06–S01, S12–S06 y S16–S12. Solo se abren desde el extremo de avance; el regreso exige que ya estén abiertos. Se guardan sus IDs y funcionan al cargar.

Lista completa de enlaces, llegadas y condiciones: [E06_MAPA_CONEXIONES.md](../E06_MAPA_CONEXIONES.md). Las coordenadas de llegada usan los pies de Nero y se comprueba físicamente que su volumen no solape sólidos.

## Bloqueos y sustitutos

H1 sigue siendo real: Centinela la entrega, el cargado rompe S03_GATE_S05 y S06_GATE_EXIT y el paso S06–S07 la exige. No consume Resonancia.

H3 todavía no existe como habilidad. El marcador E06_DEBUG_H3 en S09 guarda un permiso de depuración para inspeccionar S09–S10, S10–S12 y S12–S13. No extiende Ecos, no implementa Ancla y no consume energía. La obligatoriedad de los terminales alimentados se conserva; ninguna ruta nueva requiere energía agotable.

Los marcadores E06_DEBUG_MARA (S14) y E06_DEBUG_HORIZON (S17) abren únicamente el paso provisional. No añaden MARA/HORIZON al registro de jefes vencidos. El banner, las pistas y los rótulos indican DEPURACIÓN, simulación o contenido pendiente. No se presentan como jefes terminados.

S18 permite descanso/recuperación técnica simulada solo con E06_DEBUG_HORIZON. Si se intenta cargar S18 sin ese permiso, reaparece en S16. No implementa elección de final, epílogo, registro de finales vistos ni instantánea final de campaña; esa lógica deberá reemplazar la simulación en E09/E10.

Guardado separado user://campaign_e06_debug.json, sin migrar ni tocar campaign_v01.json de E05 o campaign.json de E04. Los flags de depuración deben eliminarse al integrar sistemas reales. El validador admite los seis IDs de checkpoint manteniendo esquema y campos existentes.

## Contenido pendiente y retirada de sustitutos

| Elemento provisional | Sustitución prevista | Revisión necesaria |
|---|---|---|
| H3 de S09 y permisos H3_DEBUG | E07: Ancla real y desafíos del segundo sector | Eliminar permiso simulado y probar energía cero, alcance y controles |
| Veya, puente S10 y geometría S07–S12 | E07; encargos completos en E10 | Rutas, retornos y persistencia del puente; coherencia narrativa |
| Guardián y catálogo enemigo pendiente | E08 | Retirar marcador y comprobar encuentros reales; no añadir arquetipos fuera de V8 |
| N-0, Mara, recapitulación y Horizonte | E09 | Retirar pasos simulados; fases, acceso y estado real de progreso |
| Testimonio, ensayo, cierre y finales | E10, después de base E09 | Reemplazar recuperación técnica simulada; requisitos y carga de finales |
| Presentación gris, interfaz/audio completos | E07–E12 según plan | Sustituir provisionales sin ampliar regiones ni sistemas |

No se implementan esas etapas en esta entrega. La aceptación estructural de E06 no equivale a campaña terminada.

## Verificación

Comando final: ./tools/verify.ps1 -Export. Godot estándar 4.7.2 y GUT 9.7.1, sin instalaciones ni actualizaciones. Registro E06_final.log; E06_preliminar.log conserva la primera comprobación.

Tests E06: 18 IDs y escenas registradas, IDs de puntos/Ecos/barreras sin duplicados, enlace inverso para cada conexión, llegadas libres de sólidos consultando PhysicsDirectSpaceState2D, seis checkpoints, bloqueos H1/H3, marcadores que no acreditan jefes reales, tres atajos de ida/vuelta persistentes, retorno cerrado, recuperación S18 protegida y recorrido de la ruta principal por sus puertas. Se repiten todas las regresiones E01–E05.

El ejecutable con --headless -- --e06-smoke carga las 18 salas, confirma permiso de H3 simulado, abre los dos nuevos atajos, guarda y carga S16; imprime E06_EXPORT_MAP: PASS al completar. Las pruebas inyectan rutas user://tests/e06_* y usan APPDATA aislado; no borran partidas reales.

Se ejecutó gráficamente -- --e06-capture (salida 0). E06_S07.png, E06_S09.png, E06_S14.png y E06_S18.png proceden del viewport. Se inspeccionan rótulos y sustitutos; se acortaron rótulos del mundo para evitar solapamiento con el checkpoint. No se declara prueba física de mando, rendimiento o recorrido humano completo. No se utilizó ni modificó MCP.

## Revisión manual

1. Abrir entregas/Ecos-E06.exe. Conservar controles anteriores: A/D o palanca, salto Espacio/A, esquiva Mayús/B, clic/X ataque/carga, Q/RB cura, E/LT Eco, F/Y interacción, C/Vista continuar y Esc/Menú pausa.
2. Completar el primer sector y abrir el paso con H1 desde S06 a S07. Descansar en S07 y avanzar al Regulador S09.
3. Confirmar el marcador H3 de depuración en S09 y avanzar por S10, visitar S11 y regresar, después S12. Abrir su atajo hacia S06 y comprobar ida/vuelta y carga.
4. Continuar S13–S14, confirmar el marcador de Mara y avanzar a S15/S16. Abrir el atajo S16–S12 y comprobar persistencia.
5. Confirmar Horizonte simulado en S17, entrar en S18 y guardar la recuperación técnica. Cargar debe mantener esa prueba de depuración; no debe aparecer un epílogo ni un jefe terminado.

B debe revisar comprensión de rutas y retornos; C los módulos reutilizables y la claridad de provisionales. Registrar revisor, fecha e incidencias; dejar pendiente si algo falla. E07 requiere vuestra aceptación y encargo posterior.

## Archivos, versión y límites

Nuevos: map_v8_gray.json, raíz y 18 escenas map_v8, map_v8.gd, test_e06.gd, lista de conexiones y evidencias. Modificados: sector01.gd, sector_room.gd, sector_overlay.gd, save_store.gd, project.godot, tools/verify.ps1, tool_versions.json y ESTADO.md.

Git main sin commit, con índice y cambios anteriores conservados. Horas humanas reales no aportadas; presupuesto E06 A8/B10/C12, total 30 h. No se convierten llamadas de Codex en horas humanas ni se marca aceptación humana automática.

Referencia consultada: [escenas y scripts Godot 4.7](https://docs.godotengine.org/en/4.7/tutorials/best_practices/scenes_versus_scripts.html). La estructura añadida reutiliza los componentes existentes sin plugins nuevos.

Resultado final: 52/52 tests, 545 aserciones; importación y exportación correctas, E06_EXPORT_MAP: PASS, salida 0. Sin errores automáticos pendientes conocidos. SHA256 de Ecos-E06.exe: FC31BD433980365B988D01A0DAFD8A98E1CFD8F7804DA0EDFE6C6E671C1965D8.
