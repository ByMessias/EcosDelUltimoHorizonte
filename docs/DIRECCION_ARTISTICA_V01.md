# Dirección artística V01 — propuesta para revisar

Estado 2026-10-25: referencia histórica sustituida por la elección del usuario de aprovechar los recursos de ecos-prueba-1. Consultar ARTE_V02_INTEGRACION.md para la dirección vigente. La bufanda y el fondo conceptual de V01 no se imponen al diseño del equipo.

Fecha: 2026-10-24. Encargo: iniciar ahora los detalles visuales para evitar problemas posteriores. Subtarea de revisión artística entre E06 y E07, sin aprobar E06 ni iniciar E07. No sustituye el alcance V8. Responsable C: nombre pendiente.

## Qué se conserva y qué se propone

Consta en el diseño: pixel art lateral, ruinas tecnológicas con formas orgánicas, tono inquietante y legible; Nero, Ecos, tres familias de escenarios y tres enemigos para V8. La referencia extensa y sus seis conceptos enemigos no amplían ese catálogo.

Propuesta nueva de esta entrega: paleta azul petróleo, metal erosionado y piedra; pañuelo luminoso de Nero; terminales cian; máquina circular al fondo como motivo tecnológico. Son decisiones candidatas, pendientes de aprobación del usuario. El motivo circular es decorativo y no añade un objeto narrativo ni una puerta funcional.

## Contrato de escala

- Resolución lógica existente: 320 × 180. La muestra la renderiza en viewport y amplía por enteros, con bandas si hacen falta. Ventana de referencia: 960 × 540.
- Un píxel de personaje equivale a una unidad del mundo. Filtrado nearest. Sin mipmaps para sprites pequeños. Revisar captura a 1× y juego a 3×.
- Módulo de suelo: 16 × 16. Decoración puede ocupar 32 × 32 o 64 × 64; solo el borde físico comunica colisión.
- Nero: dibujo de 16 × 24; collider existente de 12 × 24; origen en el centro de los pies, imagen situada de (-8,-24) a (8,0). La bufanda puede sobresalir sin ampliar la colisión.
- Acechador: collider existente 18 × 18, dibujo de hasta 24 × 32 incluyendo anticipación. Pivote en los pies. El aviso por encima pertenece al efecto, no a la caja de daño.
- No cambiar velocidades, distancias de salto o colisiones para acomodar un dibujo. Ajustar el dibujo al controlador probado.

## Paleta y lectura

Fuente editable: `resources/art_review_palette.json`. Se aplica al suelo, Nero e interfaz de muestra. El fondo generado tiene colores adicionales y necesita adaptación si pasa a producción; todavía no cumple una paleta indexada estricta.

| Uso | Hex | Regla |
|---|---|---|
| Tinta/siluetas | #101923 | Separación de pies y contorno |
| Sombra profunda | #182b35 | Fondo y caras inferiores |
| Metal | #29434a | Detalle de bajo contraste |
| Piedra | #527071 | Masa del suelo físico |
| Borde claro | #91a29a | Superficie de apoyo |
| Eco | #8ae0ce | Elemento resonante; contorno y forma además de color |
| Aviso | #d9a45c | Anticipación o caducidad, acompañado de señal geométrica |
| Peligro | #df846f | Ojo enemigo y daño |
| Capa de Nero | #38516b | Silueta azul con pañuelo claro |

Fondo oscuro y menos contrastado que las superficies jugables. No dibujar plataformas falsas en la decoración. Evitar que detalles luminosos decorativos compitan con un Eco seleccionable. La máquina circular de esta muestra tiene mucho detalle: simplificarlo si distrae en el recorrido.

## Capas y recursos

Orden de producción: fondo distante → arquitectura media → suelo físico → personajes y objetos → efectos → interfaz. El fondo actual es una imagen aplanada; no se presenta como parallax terminado.

`assets/art_review/ruinas_fondo_v01.png`: concepto raster generado con la herramienta integrada imagegen, copiado al proyecto. Original de 1672 × 941, prácticamente 16:9, muestreado a 320 × 180 para esta prueba. Esa reducción no garantiza una cuadrícula original uniforme; debe redibujarse por capas y módulos o sustituirse antes de declararlo fondo definitivo. Es opaco y se usa como fondo; no como sprite recortado.

`scripts/art_review/nero_skin.gd`: dibujo original definido sobre una cuadrícula de un píxel; dos poses de piernas para probar lectura al moverse. No es la colección completa de animaciones. `stalker_skin.gd`: propuesta dibujada por código sobre la IA existente; incluye placas, patas y aviso de ataque. Falta pulirla y convertirla a un conjunto de fotogramas si se aprueba.

La sala utiliza escenas y scripts nuevos; hereda comportamiento de Nero y Acechador sin reemplazar sus scripts compartidos. No sustituye la escena principal del proyecto. Ninguna decisión visual de muestra se considera aprobada por pasar pruebas automáticas.

## Producción después de aprobar la muestra

1. Cerrar paleta, silueta de Nero y nivel de detalle del fondo. Registrar la aprobación y captura de referencia.
2. Preparar módulos reutilizables del primer sector: suelo, pared, esquina, plataforma, soporte, terminal y puerta. Validar uniones antes de decorar otras salas.
3. Completar Nero: reposo 2, carrera 6, salto/caída 2, dos golpes 3+3, carga 2, esquiva 3, daño 1, muerte 4, pulso 3 y curación 3 fotogramas como presupuesto inicial revisable. Sin nuevas mecánicas.
4. Terminar Acechador; después Guardián y Devorador en E08. Mantener los tiempos de anticipación y ventanas del combate, con eventos visuales sincronizados.
5. Vestir S01–S06 con el kit aprobado. Segundo kit en E07; jefes en E09; interfaz y audio completos en E11. Reestimar horas antes de producir: este trabajo consume el presupuesto artístico existente, no añade semanas.

No producir las 18 salas con un fondo único ampliado. Tres familias de escenario reutilizando módulos; diferencias por arquitectura, proporción de vegetación y acentos. Si el presupuesto no permite todo, reducir variación decorativa antes de ocultar señales o recortar estados de ataque.

## Lista para aceptar un recurso

- Archivo fuente editable y exportación versionada; autor/procedencia y uso registrados. Nuevas versiones como v02 hasta aprobación; no reemplazar a ciegas.
- PNG RGBA con transparencia real en personajes; fondo opaco cuando corresponda. Sin bordes de recorte ni píxeles semitransparentes accidentales.
- Cuadrícula uniforme, frames del mismo tamaño, pivote de pies estable, orientación y margen de efectos comprobados.
- Colisiones y daño coinciden con las ventanas del controlador; no derivar colisión automáticamente del contorno de arte.
- Reposo, movimiento, salto, daño y ataque se leen a 320 × 180; no basta una ilustración ampliada.
- Revisar Eco dormido, seleccionado, activo y a punto de caducar; señal por forma además de color. La muestra conserva su dibujo previo, pendiente de acabado.
- Revisar la ventana 960 × 540 y una ventana de otra proporción. Sin recortes de interfaz ni distorsión. Mando y accesibilidad requieren prueba humana aparte.

## Cómo revisar esta entrega

Abrir `scenes/art_review/sala_referencia.tscn` en Godot y pulsar F6. Alternativa desde PowerShell en el proyecto: `./tools/ver-muestra-visual.ps1`.

A/D: mover; Espacio: salto; Shift: esquiva; E: Eco; clic: ataque; Q: curación; R: reiniciar muestra; H: ocultar/mostrar interfaz; V: ocultar/mostrar fondo. Cerrar la ventana para salir. Reiniciar recupera también al Acechador. La muestra no lee ni escribe partidas.

Revisar: ambiente deseado, tamaño de Nero, lectura de enemigo y plataformas, exceso de detalle y comodidad de interfaz. Comunicar cambios concretos antes de extender el kit. La terminal dibujada es decorativa; el Eco sí usa el sistema real. Esta sala es una muestra artística, no una sala adicional de campaña.

Documentación técnica consultada para Godot 4.x estable: [resoluciones](https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html), [animación de sprites](https://docs.godotengine.org/en/stable/tutorials/2d/2d_sprite_animation.html). Motor ejecutado: 4.7.2, sin actualización de dependencias.
