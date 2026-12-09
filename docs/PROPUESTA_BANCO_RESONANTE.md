# Propuesta de progresión · Banco resonante

Estado histórico: esta propuesta de E13 queda sustituida por el encargo VIVO-V1 del 2026-12-09. El usuario solicita ahora fragmentos y compras. La implementación autorizada se define en VIVO_V1_INTEGRACION.md: no se presentan los cuatro componentes de esta propuesta como funciones entregadas.

Origen: comentario del usuario durante E13 sobre orientación, velocidad, dificultad, encuentros evitables y progreso mediante mejoras. Esta propuesta es una recomendación de diseño de Codex; no forma parte de la alfa V8 ni se presenta como implementada o aprobada.

## Experiencia propuesta

Nero vuelve al taller de Orun en el Refugio con componentes encontrados al explorar. En un banco visible consulta sus mejoras y decide en qué orden invertir. El objetivo es que explorar y regresar tengan una consecuencia jugable, además de los encargos y finales existentes. Se reutilizan el banco y los recursos visuales del equipo.

El banco se ve desde el comienzo y se habilita al recuperar el regulador del Centinela. Orun explica el motivo. La compra es opcional; todo el recorrido y los tres finales siguen funcionando con las estadísticas básicas. La elección de final depende de los encargos y decisiones existentes, nunca de comprar mejoras.

## Primera versión acotada

Cuatro componentes únicos, uno por escondite: Canal S02, ramal del Registro S05, Mercado S08 y extremo del Testimonio S11. Identificadores propuestos: PART_S02_A, PART_S05_A, PART_S08_A y PART_S11_A. Se recogen una vez, no reaparecen al morir y no se obtienen repitiendo enemigos. Los objetos narrativos y las mejoras actuales de vida se conservan.

| Mejora opcional | Coste | Efecto propuesto | Requisito |
|---|---:|---|---|
| Filo I | 1 componente | Daño físico +10 %: 11 / 16,5 / 27,5 | Centinela |
| Impulsor | 1 componente | Recarga de esquiva de 0,55 a 0,45 s | Centinela |
| Filo II | 2 componentes | Daño físico +20 % total: 12 / 18 / 30 | Filo I |

Las cifras son parámetros para probar, no equilibrio validado. La velocidad normal, el salto y la ventana de invulnerabilidad no se mejoran en el banco. Así se conserva la lectura de plataformas y ataques. Cuatro componentes permiten obtener las tres mejoras; la decisión inicial es su orden, evitando castigar de manera irreversible a quien esté aprendiendo.

## Persistencia y compatibilidad

Los componentes se registran en la lista existente de objetos únicos; las compras en flags estables BENCH_FILO_1, BENCH_IMPULSOR y BENCH_FILO_2. El saldo se calcula como componentes recogidos menos el coste de mejoras compradas. No hay otro contador que pueda desincronizarse. No se consumen registros, testimonios ni Resonancia.

La compra valida requisito y saldo, guarda una sola transacción y aplica estadísticas únicamente tras confirmarla. Cerrar o cancelar no gasta recursos. Morir, cargar o volver de un final no duplica compras. Las estadísticas se aplican sobre copias locales de los recursos del personaje, sin modificar globalmente otras escenas.

Una partida anterior mantiene todos sus avances y puede regresar a recoger los componentes. Las instantáneas previas al final incluyen las mejoras igual que el resto de los objetos y misiones. No se eliminan datos para actualizar.

## Trabajo que añade al alcance

Interacción y pantalla del banco, cuatro recogidas nuevas, configuración de costes/efectos, estados visuales de mejora y saldo, explicación de Orun, persistencia y compatibilidad, pruebas de compra fallida y duplicación, equilibrio de los tres jefes y revisión humana. Debe actualizarse ALCANCE_V8 y el catálogo antes de implementarlo; el V8 aprobado excluye moneda y tiendas.

No se añaden armas distintas, rarezas, árbol extenso, recursos aleatorios, reinicios de progreso ni sistemas propios de Hades II. La referencia del usuario se interpreta como el deseo de una exploración con recompensas y decisiones, conservando la identidad de Ecos.

## Criterios de aceptación de la propuesta

- Una persona comprende dónde mejorar y por qué volver al Refugio.
- Recoger cada componente, morir y cargar lo conserva una sola vez.
- Cancelar o fallar el guardado no descuenta componentes ni aplica efectos.
- Las tres mejoras se aplican una vez y persisten sin alterar otros personajes.
- Una campaña básica sin compras sigue llegando a los tres finales.
- El banco y sus recompensas se revisan en la partida humana, no solo mediante tests.

Recomendación: probar primero las correcciones de acceso y orientación de E13 y después realizar una iteración explícita de progresión con este diseño. Incorporarlo cambia el catálogo congelado; requiere revisar el plan de cierre y repetir las comprobaciones afectadas.
