# Matriz E14 · 0.8.0-rc1

Fuente: bce047153eee57c1efa512d64af2bb13dcb1cfbd. Resultados técnicos en E14_INFORME.md; criterios originales en ../QA_Y_ENTREGA.md. No se sustituyen pruebas manuales por automatización. Solo hay un equipo; no hay mando físico disponible.

| Criterio | Evidencia técnica ejecutada | Revisión pendiente |
|---|---|---|
| QA01 movimiento | Regresión y piloto físico a 150 px/s | Teclado y mando humanos; mando no disponible |
| QA02 Eco ocupado | Suite completa GUT | Uso manual en combate |
| QA03 caducidad y pausa | Suite completa GUT | Sin aprobación humana atribuida |
| QA04 energía en accesos | Piloto completa ruta sin inyectar energía | Repetir manualmente accesos con energía cero |
| QA05 impactos coincidentes | Suite completa GUT | Sin aprobación humana atribuida |
| QA06 curación interrumpida | Suite completa GUT | Sin aprobación humana atribuida |
| QA07 recogida y carga | Suite completa y recorrido conservan progreso | Sin aprobación humana atribuida |
| QA08 guardado inválido | Regresión con almacenamiento aislado | Sin aprobación humana atribuida |
| QA09 muerte y atajos | Persistencia cubierta por regresión | Prueba manual después de morir |
| QA10 S01–S18 | Recorrido físico automático, 128 comprobaciones | Una partida humana completa sin saltos |
| QA11 requisitos de finales | Regresión completa y finales nativos | Sin aprobación humana atribuida |
| QA12 final y continuar | Tres finales y regreso a S16 en piloto; smoke nativo | Cerrar/continuar manualmente |
| QA13 nueva partida | Smoke de menú y regresión de conservación | Revisar confirmación con partida existente |
| QA14 opciones | Regresión y entradas sintéticas nativas | Dispositivos reales y escucha de mezcla |
| QA15 siluetas y señales | Nueve capturas + tres de benchmark; dos inspeccionadas | Legibilidad y comodidad humana a escala real |
| QA16 copia limpia | Importación, 141 tests y exportación desde archivo Git sin caché | Revisión del procedimiento; no es un segundo equipo |
| QA17 otro equipo | No ejecutado | No disponible |
| QA18 carga gráfica | 18 casos en ejecutable; JSON, capturas y memoria Windows | Generalizar requiere más equipos y sesión prolongada |
| QA19 cerrar antes de decidir | Regresión transaccional y smoke de finales | Repetir cierre manual |
| QA20 distribución | ZIP CRC, hashes EXE/PCK, créditos/licencias e instrucciones | Confirmar nombres, autorías y permisos del arte del equipo |

Registrar persona, fecha, dispositivo, versión, pasos y resultado en E14_FORMULARIO.txt. Las filas técnicas positivas no significan aceptación humana de E14. No se inicia E15 automáticamente.
