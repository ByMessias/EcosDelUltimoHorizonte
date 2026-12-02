# Ecos del Último Horizonte

## Documento integral de diseño de videojuego

Versión 1.0 propuesta · 14 de octubre de 2026 · Motor objetivo Godot 4 · Juego individual 2D

El jugador encarna a Nero, un recolector capaz de devolver temporalmente al presente fragmentos del pasado. Explora una civilización en ruinas, aprende a utilizar sus Ecos y decide qué debe conservarse cuando recordar empieza a poner en peligro a quienes siguen vivos.

Este documento fija una versión coherente del juego para orientar el prototipo y la producción. La experiencia central consiste en interpretar un escenario, activar una manifestación temporal y aprovecharla para desplazarse, combatir o comprender una historia. La aventura culmina en una decisión con pérdidas reales en sus tres desenlaces.

### Cómo leer las decisiones

- **Base conservada:** elementos establecidos en «test guia (por completar).docx»: título, género, protagonistas, Asteria, ocho regiones, seis jefes principales, ocho habilidades nombradas y tres orientaciones de final.
- **Diseño propuesto:** todas las reglas concretas, escenas añadidas, explicaciones causales, conexiones, misiones, consecuencias y especificaciones que desarrollan esa base. Son decisiones de esta versión para revisión del autor; no se atribuyen al archivo original.
- **Ajustable mediante pruebas:** cantidades de salas, estadísticas, tiempos, costes, dificultad y duración. Son objetivos o valores iniciales, no resultados medidos.

Las secciones siguientes adoptan el diseño propuesto como referencia operativa. Un cambio en las reglas de los Ecos debe revisarse también contra progresión, guardado, personajes y finales.

### Índice de trabajo

1. Identidad y alcance
2. Premisa y reglas del mundo
3. Sociedad actual y conflicto
4. Cronología de Asteria
5. El Horizonte y el propósito de N-0
6. Nero y controles
7. Personajes y misiones
8. Sistema de Ecos
9. Combate y Resonancia
10. Progresión y mejoras
11. Regiones y mapa
12. Enemigos
13. Jefes
14. Trama y revelaciones
15. Finales y consecuencias
16. Secretos y economía
17. Dirección visual sonido e interfaz
18. Apertura y primera hora
19. Arquitectura de Godot y producción
Anexos A a G: contratos de sala, pruebas, registro de decisiones, glosario, referencias técnicas, inventario de salas y estados de misiones.

## 1 Identidad y alcance

**Base conservada.** Metroidvania lateral de acción, aventura y misterio, con pixel art estilizado, ruinas tecnológicas y un mapa interconectado.

**Diseño propuesto.** Primera plataforma de producción: PC, con teclado y mando. Experiencia individual, sin conexión obligatoria. No hay multijugador, generación procedural, construcción, fabricación de objetos, equipo aleatorio ni múltiples armas. La personalización procede de dominar habilidades y mejorar capacidad de vida y Resonancia. Las consolas quedan fuera del compromiso inicial.

La campaña objetivo dura entre 6 y 8 horas en una primera partida; descubrir las historias y secretos puede llevar entre 9 y 12. Estas duraciones deben medirse en pruebas. El objetivo de contenido es de 72 salas, 8 regiones, 6 jefes principales, 1 minijefe y 6 arquetipos enemigos con variaciones limitadas. Es una referencia de alcance, no una obligación de rellenar salas.

### Pilares verificables

1. **Leer el pasado para actuar.** Cada región introduce o combina una interacción con Ecos que cambia una decisión del jugador.
2. **Moverse y combatir con claridad.** Todo daño relevante tiene una señal reconocible y una respuesta disponible con las habilidades adquiridas.
3. **Construir una identidad mediante decisiones.** Nero toma decisiones sobre personas y recuerdos antes del final; las historias opcionales proporcionan medios concretos para la tercera solución.

### Ciclo de juego

Explorar una sala → detectar una huella → interpretar qué puede cambiar → activar un Eco → atravesar o resolver un encuentro → obtener acceso, conocimiento o una mejora → abrir un atajo → volver con capacidades nuevas.

El combate no aparece en todas las salas. La referencia inicial es alternar exploración, desafío y descanso; no encadenar más de tres encuentros obligatorios sin una zona segura. Una sala puede ser breve y cumplir una sola función clara.

### Criterio de recorte

Si la producción supera la capacidad disponible, se reducen salas, variantes y escenas accesorias. Se conservan las reglas centrales, los arcos necesarios y la posibilidad de entender los tres finales. La plantilla, presupuesto y calendario real deben fijarse con los recursos del equipo; este diseño no los presupone.

## 2 Premisa y reglas del mundo

**Base conservada.** Los acontecimientos dejan Ecos. Asteria aprendió a utilizarlos y trató de conservar a sus habitantes. La catástrofe mezcló estados del pasado con el presente.

**Diseño propuesto.** Un Eco es una huella física incompleta de un acontecimiento. Una memoria humana es una interpretación biológica. Un registro ordinario es una representación escrita, sonora o visual. Pueden describir lo mismo, pero son soportes distintos.

### Las nueve reglas canónicas

1. Los acontecimientos ordinarios dejan huellas, pero solo algunas tienen coherencia suficiente para producir un Eco utilizable. La mayoría se dispersa sin efecto perceptible.
2. Un Eco necesita un soporte: materia del lugar, un cristal de archivo o una infraestructura de Asteria. No puede manifestarse en cualquier sitio.
3. El Resonador aporta sincronización. No crea un acontecimiento nuevo ni transporta físicamente a Nero al pasado.
4. Un objeto manifestado puede ejercer fuerza y sostener cuerpos. Al extinguirse, esa materia desaparece. Las consecuencias presentes de su interacción no se deshacen automáticamente.
5. Destruir un Eco elimina su manifestación y la información que solo existía en ese soporte. No borra retroactivamente el acontecimiento, los descendientes ni los documentos ordinarios.
6. Un Eco humano puede desarrollar continuidad consciente si su soporte registra experiencias nuevas. Una grabación repetitiva no tiene por ello la misma capacidad. Veya sí conserva experiencias y decide.
7. Ningún Eco garantiza ser una reproducción fiel. Puede contener omisiones o una reconstrucción manipulada. La procedencia debe contrastarse con otras pruebas.
8. La manifestación necesita energía y coherencia. Los Ecos locales estables admiten activaciones repetidas; el daño del Horizonte procede de la sincronización de grandes redes, no de un contador secreto de pulsos del jugador.
9. Nero puede formar recuerdos y cambiar psicológicamente, pero su firma personal no se indexa en la red de Ecos. Esa anomalía tiene una causa técnica y límites definidos en la sección 5.

### Qué significa perder el pasado

Un hospital alimentado por Ecos deja de funcionar si pierde su soporte energético; sus antiguos pacientes no desaparecen. Una familia puede olvidar una voz si solo la conservaba un cristal, pero sigue recordando que esa persona existió. Veya deja de manifestarse si se destruye su ancla, porque su existencia actual depende de ella.

Estas diferencias deben mostrarse en acciones y escenas breves. El jugador no necesita aprender una teoría completa antes de jugar.

Después de Olvido o Transformación, los acontecimientos siguen dejando huellas naturales. Lo que cesa es la infraestructura capaz de estabilizarlas y manifestarlas a esta escala. El final no altera retroactivamente una ley del universo ni garantiza que nadie pueda investigar el fenómeno en un futuro lejano.

## 3 Sociedad actual y conflicto

**Diseño propuesto.** Las comunidades actuales son descendientes de supervivientes y migrantes posteriores. Asteria dejó de existir como organización, no desapareció toda la humanidad. Su tecnología se usa de forma parcial y desigual.

Refugio de Ceniza vive del agua filtrada, reparación de herramientas, cultivo y rescate de materiales. Tiene un depósito accionado por un mecanismo antiguo y una alternativa manual insuficiente. La comunidad necesita recuperar piezas, no restaurar toda la civilización.

Tres posiciones sociales aparecen mediante personajes y encargos, sin sistema de reputación:

- **Conservar:** mantener los servicios y voces que todavía sostienen a la comunidad.
- **Desconectar:** sustituir la tecnología inestable aunque implique pérdidas.
- **Documentar y adaptar:** registrar conocimiento y construir medios que funcionen sin manifestaciones.

Mara está cortando nodos peligrosos. Algunos cortes impiden accidentes; otros destruyen servicios y seres conscientes. El conflicto no depende de demostrar que todo lo que hace es equivocado, sino de cuestionar su decisión de imponer una única salida.

### Incidente que pone en marcha la aventura

El filtro de Refugio pierde su Eco operativo. Nero intenta recuperarlo y encuentra una señal de N-0 en un conducto de mantenimiento. Acepta explorar las Galerías para recuperar un regulador y seguir esa señal. Así se unen necesidad comunitaria y búsqueda personal.

El deterioro no avanza con el reloj real. No hay aldeanos que mueran porque el jugador explore despacio. Los cambios se disparan por hitos visibles de la historia y se anuncian antes de que sean irreversibles.

## 4 Cronología de Asteria

**Diseño propuesto.** El año 0 es la catástrofe; la campaña ocurre en el año 300. Las fechas son referencia interna, no texto que deba recitarse al jugador.

| Fecha | Acontecimiento y consecuencia |
|---|---|
| Año -90 | Uso industrial de Ecos; la sociedad empieza a depender de su estabilidad. |
| Año -24 | Reconstrucciones humanas parciales. Se descubren límites de continuidad y fidelidad. |
| Año -12 | Crisis de coherencia de la red. El gobierno financia Horizonte como conservación masiva; pretende resolver los fallos mediante una referencia común. |
| Año -4 | Mara dirige la sincronización; Orun trabaja en mantenimiento y contención. Ambos conocen riesgos, con grados distintos de responsabilidad. |
| Año -1 | Se crea N-0, organismo artificial con firma desacoplada, pensado como interfaz de arranque y cierre de la red. |
| Año 0 | El ensayo global mezcla recuerdos incompatibles. El apagado de emergencia colapsa infraestructuras. Mara coloca a N-0 en suspensión; Orun queda en una cámara médica. |
| Año 1 en adelante | Mara mantiene su cuerpo mediante ciclos de reparación resonante. Pierde continuidad de algunos recuerdos y reconstruye otros con registros. |
| Año 250 | Una avería despierta a Orun, que tenía 26 años biológicos al entrar en suspensión. Vive y envejece normalmente desde entonces. |
| Año 264 | Veya muere en una inundación contemporánea. Un nodo médico activo conserva su patrón y lo mantiene en el barrio sumergido. No fue habitante de Asteria. |
| Año 298 | La apertura de sellos de mantenimiento despierta a Nero. Aprende a vivir como recolector con ayuda de Orun. |
| Año 300 | Mara acelera la desconexión de nodos ante un aumento medido de inestabilidad. Comienza la campaña. |

### Responsabilidades

Mara no provocó deliberadamente la catástrofe, pero aceptó continuar un ensayo que sabía incompleto. Orun obedeció órdenes de mantener la conexión y después abrió evacuaciones. Su ayuda posterior no elimina esa responsabilidad.

Nero no es la reencarnación de una persona histórica. Fue creado con lenguaje, capacidades motoras y procedimientos básicos, pero sin biografía implantada. Los recuerdos ajenos que experimenta son filtraciones de la red, no pruebas de una vida anterior.

## 5 El Horizonte y el propósito de N-0

**Base conservada.** El Horizonte es una inteligencia surgida de millones de recuerdos y ofrece a Nero un pasado perfecto.

**Diseño propuesto.** Se distinguen cuatro términos: Proyecto Horizonte, programa de conservación; Red Horizonte, infraestructura distribuida; Núcleo Horizonte, inteligencia emergente; Último Horizonte, catástrofe del año 0. La región final contiene el núcleo y parte de su cámara de sincronización.

El núcleo intenta resolver las contradicciones entre recuerdos imponiendo una versión común. Confunde continuidad con repetición: interpreta el cambio y la pérdida como errores que debe corregir. Puede recombinar voces y manifestar recuerdos almacenados, pero no conoce hechos ajenos a sus soportes ni controla a distancia cualquier objeto.

### Función de Nero

N-0 fue diseñado como interfaz capaz de recibir patrones incompatibles sin devolver a la red una identidad personal que se multiplicase en bucle. Su organismo mantiene una firma resonante variable; la red no puede consolidarla como un Eco personal.

Otras personas pueden recordar a Nero y grabarlo con medios ordinarios. Sus acciones pueden dejar efectos y huellas del entorno. Un Eco de una sala puede conservar una puerta abierta por él, pero no reconstruir una identidad estable de Nero. No desaparecen por ello sus consecuencias ni su capacidad moral.

Nero tiene memoria biológica: recuerda a Lyra, aprende rutas y conserva sus decisiones. La pantalla «MEMORIA: VACÍA» del prólogo describe su estado al crearlo, no una incapacidad permanente para recordar.

Su función original era estabilizar el arranque del archivo total. El protocolo también permite conducir un apagado, porque toda red necesita liberar su carga. La tercera solución combina ese protocolo con un mapa de descarga y un archivo independiente. Nero no obtiene un poder nuevo por reunir objetos: aprende a utilizar una capacidad existente de otra forma.

### Límites y coste

Nero no puede absorber indefinidamente recuerdos, copiar habilidades arbitrarias, resucitar muertos ni anular cualquier tecnología. Necesita contacto con un puerto compatible, el Resonador y la red de descarga preparada. El procedimiento final destruye su interfaz resonante de manera irreversible, pero conserva su cuerpo y memoria biológica.

Durante la campaña se muestra el riesgo a pequeña escala: al estabilizar un nodo, su brazo pierde temporalmente sensibilidad y el Resonador se sobrecalienta. Orun confirma que repetirlo a escala global extinguirá su capacidad. El coste se informa antes de la elección.

## 6 Nero y controles

**Diseño propuesto.** Nero comienza la campaña tras dos años como recolector. Es reservado, observador y práctico; puede usar humor seco, pero no responde siempre con indiferencia. Su necesidad inicial de demostrar que tuvo un pasado se transforma al reconocer el valor de sus relaciones presentes.

No existe un sistema de moralidad numérica. Las decisiones se registran por acciones concretas. Los diálogos permiten pedir información y elegir un compromiso cuando corresponde; no se construyen árboles extensos para cada conversación.

### Movimiento inicial

Caminar, correr con la misma entrada analógica, salto de altura variable, descenso a través de plataformas unidireccionales, agarre breve al borde solo en puntos diseñados, esquiva terrestre y ataque. No hay escalada libre ni salto de pared. El segundo salto y el dash aéreo llegan después.

Valores iniciales: velocidad máxima 180 píxeles por segundo; aceleración 1.400; gravedad 1.200; impulso de salto 390; tolerancia al salto tras abandonar borde 0,10 segundos; memoria de pulsación de salto 0,12 segundos. La escala de referencia es 320 × 180 píxeles. Las distancias finales se ajustan con el controlador real, no mediante cálculos aislados.

### Controles predeterminados y reasignables

| Acción | Teclado y ratón | Mando tipo Xbox |
|---|---|---|
| Movimiento | A y D; S para bajar | Palanca izquierda o cruceta |
| Salto | Espacio | A |
| Ataque; mantener para cargar | Botón izquierdo | X |
| Esquiva o Dash Resonante | Mayúsculas | B |
| Pulso Eco; mantener para Ancla | E | Gatillo izquierdo |
| Contraataque o Reflejo | Botón derecho | Botón superior izquierdo |
| Interactuar y hablar | F | Y |
| Curar | Q | Botón superior derecho |
| Técnica ofensiva | R | Gatillo derecho |
| Eco Inverso sobre objetivo | C | Cruceta arriba |
| Resonancia Máxima | V | Pulsar palanca derecha |
| Mapa | Tabulador | Vista |
| Pausa | Escape | Menú |

El mando usa dirección para ataque aéreo descendente. No se exige apuntar con precisión mediante ratón. Los objetivos de Eco se seleccionan por proximidad y dirección, con indicador visible y opción de cambiar entre objetivos cercanos. Forma Resonante transforma el dash al entrar en un conducto compatible; no añade otro botón.

La pausa detiene juego y temporizadores, incluso en combates. La curación y las animaciones de habilidad respetan la misma lógica en teclado y mando.

## 7 Personajes y misiones

### Lyra y las rutas del mañana

**Base conservada.** Cartógrafa impulsiva, curiosa y orientada al futuro.

**Diseño propuesto.** Quiere abrir una ruta segura entre comunidades que no dependa de plataformas resonantes. Al principio considera suficiente dibujar caminos; descubre que también necesita negociar recursos y escuchar a sus habitantes.

Su misión tiene tres hitos: registrar un paso mecánico en Galerías, abrir un puente físico desde Torres y entregar los planos de válvulas encontrados en Ciudad Original. Nero activa mecanismos permanentes con piezas locales; no lleva una carga de escolta. Lyra instala después los cambios al siguiente descanso.

Recompensa funcional: estaciones de viaje rápido y un plano de descarga que conecta regiones sin sobrecargar soportes. El viaje rápido básico se abre tras Guardián del Puerto; terminar su historia habilita el trazado seguro necesario para Transformación. Su epílogo depende de si el mundo puede seguir usando esas rutas.

El plano identifica físicamente canales de servicio y antiguos disipadores junto a esos caminos. Lyra aporta la cartografía y la reconexión de accesos; Orun verifica la compatibilidad eléctrica. No se supone que un mapa de carreteras, por sí solo, pueda descargar el núcleo. Las estaciones de viaje rápido son cabinas mecánicas reparadas, no teletransportes que necesiten una nueva regla temporal.

### Orun y lo que decidió ocultar

**Base conservada.** Mecánico anciano que mejora el Resonador y participó en Horizonte.

**Diseño propuesto.** Tiene 76 años biológicos. Ocultó el origen de Nero porque temía que Mara o el núcleo lo utilizaran; también evitaba admitir su responsabilidad. Enseña mantenimiento y vende mejoras, pero no puede resolver el conflicto por Nero.

Su misión requiere encontrar un registro de evacuación en Galerías y una orden firmada en Mar de Cristal. Al confrontarlo, reconoce su colaboración y entrega el protocolo completo de cierre. No se bloquea por elegir una respuesta emocional; el jugador puede posponer la conversación y retomarla.

Recompensa: módulo de aislamiento. Funciona en el final transformador y demuestra en una prueba segura que Nero puede conducir una descarga sin copiar una identidad. Si la misión no se completa, Orun sigue ofreciendo mejoras; no se castiga al jugador bloqueando servicios básicos.

### Veya y una vida que continúa

**Base conservada.** Joven sostenida por un Eco que descubre que murió décadas atrás.

**Diseño propuesto.** Es consciente, aprende y mantiene recuerdos nuevos en su ancla. Cree que los intervalos en que el barrio se apaga son sueños. Su objetivo es localizar a las personas a las que intentó ayudar durante la inundación.

Primero ayuda a Nero a cruzar el barrio. Más tarde encuentran un registro civil ordinario que confirma su muerte hace 36 años. La revelación no implica que sus experiencias actuales sean falsas o carentes de valor.

La misión «Una voz fuera del cristal» exige recuperar tres testimonios en Ciudad Sumergida, Bosque Quieto y Mar de Cristal. Tras conocer la verdad, Veya decide grabar su propio relato y autoriza exportar la información del barrio sin mantener su manifestación. Nero no elige en su lugar si merece existir.

Recompensa: método comprobado de exportación a un soporte ordinario y consentimiento de Veya. Su grabación no es una copia consciente. La pérdida de Veya sigue siendo real en los finales que extinguen manifestaciones. El Archivo conserva su continuidad resonante, pero la somete a la sincronización del núcleo.

### Mara y el coste de la certeza

**Base conservada.** Científica superviviente que destruye Ecos para evitar otra catástrofe.

**Diseño propuesto.** Sus instrumentos muestran un riesgo real. Cree que cualquier restauración a escala global repetirá el desastre y no confía en que la sociedad acepte perder voluntariamente sus archivos.

Mara asume que la desconexión completa también terminará con su vida, sostenida por reparación resonante. No se reserva una excepción secreta. Su error consiste en convertir una evaluación técnica en autoridad absoluta y omitir otras formas de preservación.

Antes de combatir, muestra un nodo que Nero reactivó y que está creciendo fuera de control. Tras su derrota pierde el dispositivo de supresión, pero sigue viva para la decisión. Si se preparó Transformación, examina los tres componentes y reconoce que el procedimiento es ejecutable, sin prometer que sea indoloro.

### El Horizonte

Ofrece a Nero una infancia compuesta de recuerdos de otras personas y de sus preferencias observadas. El jugador ve costuras: una voz repetida, un lugar incompatible, una frase de Veya pronunciada por otra figura. Su tentación resulta comprensible, pero el juego no presenta ese pasado como una verdad recuperada.

La entidad habla poco durante ataques. Las conversaciones importantes ocurren antes del combate o en pausas seguras. Sus voces múltiples deben tener subtítulos con un identificador común y cambios de timbre comprensibles.

## 8 Sistema de Ecos

### Tipos y condiciones

**Diseño propuesto.** Hay tres tipos funcionales: recuerdo narrativo, objeto manifestable y soporte consciente. Los dos primeros comparten detección y lenguaje visual; los soportes conscientes se gestionan como personajes, no como plataformas con vida.

Cada Eco tiene una condición persistente: estable, deteriorado o extinguido. Un Eco no extinguido puede estar inactivo, anunciando activación, activo o disipándose. «Presente» y «Recordado» describen la apariencia de la sala; «Perdido» deja de usarse como un estado equivalente a esos dos.

### Activación básica

Pulso Eco selecciona un objetivo visible a un máximo inicial de 80 píxeles. El radio exacto se ajustará a la cámara. El alcance y una línea de conexión indican inequívocamente qué se activará. No hay objetivos obligatorios ocultos detrás de decoración opaca.

Los terminales de ruta obligatoria suministran su propia energía y activan un grupo fijo de objetos sin coste personal. Los Ecos opcionales o de combate cuestan 10 puntos de Resonancia. La interfaz distingue un terminal alimentado de una activación personal antes de confirmar.

Duración inicial de objeto simple: 5 segundos. Aviso previo de aparición: 0,25 segundos. Aviso de caducidad: último segundo, mediante pulso visual y sonido. Los tiempos de un recorrido obligatorio incluyen margen sobre el tiempo mínimo medido de un jugador competente.

### Ancla Temporal

Mantener Pulso sobre un Eco ya activo lo fija, hasta 8 segundos adicionales. Consume 5 puntos por segundo en usos personales. En terminales obligatorios consume la alimentación local y no requiere Resonancia de Nero. Soltar el botón inicia una salida de 0,5 segundos; el aviso visual nunca desaparece.

Solo puede existir un anclaje personal. Activar otro lo sustituye después de mostrar cuál se perderá. Las salas obligatorias no exigen mantener un botón mientras se ejecuta una combinación difícil: hay opción de alternar pulsación y pulsación mantenida.

Durante el anclaje Nero puede moverse y atacar. La conexión se rompe al cambiar de sala, quedar sin energía, superar 160 píxeles de distancia o recibir un golpe; en todos los casos se aplica la salida de 0,5 segundos. Los trayectos obligatorios se diseñan dentro de ese alcance. Las conversaciones seguras pausan el juego como el menú y no permiten perder una plataforma mientras se lee.

Límite inicial de tres objetos activados personalmente a la vez, incluido el anclado. El cuarto sustituye al más antiguo después de indicarlo, con su aviso de salida. Un terminal puede activar un conjunto preparado de hasta seis objetos. Los recuerdos narrativos no ocupan esos cupos. Estos límites pueden ajustarse tras medir claridad y rendimiento, sin convertirlos en un secreto para el jugador.

### Eco Inverso

Devuelve un objeto marcado a su estado previo preparado: ascensor abajo, válvula cerrada o contrapeso en origen. No rebobina enemigos, salud, diálogos, economía ni la simulación global. Tiene dos estados definidos y una transición ensayada por objeto. Cuesta 15 de Resonancia fuera de terminales alimentados.

### Colisiones y situaciones límite

Si un objeto sólido va a aparecer donde hay un personaje, permanece como previsualización hasta que el volumen esté libre. La activación no cobra energía mientras está bloqueada. No empuja a Nero a través de paredes ni lo mata por aparecer dentro.

Al desaparecer una plataforma, Nero cae según las reglas normales. Si cae en un peligro de escenario, pierde 10 de vida y reaparece en el último punto seguro de esa sala; a cero de vida vuelve al checkpoint. Ninguna caída lo deja en una cámara sin salida. Los enemigos pueden caer y morir, pero los objetos de misión no se pierden con ellos.

Los temporizadores no se reinician explotando pausa o apertura del mapa. Cambiar de sala cancela los Ecos personales y sus costes. Al volver, la sala recupera su estado transitorio inicial, conservando puertas, objetos recogidos y cambios permanentes.

### Enseñanza

Cada regla se introduce sin enemigo, se practica con una variación y se combina con peligro después. La primera puerta reconstruye su mecanismo abierto y un paso seguro; no se muestra simplemente una puerta intacta bloqueando el acceso.

El jugador ve por adelantado la silueta de una plataforma esencial. Los secretos pueden requerir observación, pero no pulsar en cada pared. Las huellas decorativas nunca usan exactamente el indicador de un objeto interactuable.

## 9 Combate y Resonancia

### Acciones y valores iniciales

**Diseño propuesto, ajustable.** Vida inicial 100; Resonancia máxima 100. No existe barra de resistencia para ataques físicos.

| Acción | Daño o efecto inicial | Coste y límite |
|---|---|---|
| Combo físico | 10, 10 y 15 | Sin coste; tercer golpe tiene mayor recuperación |
| Cargado | 25; interrumpe enemigos ligeros | Carga 0,6 segundos; no rompe barreras selladas |
| Golpe de Ruptura | Cargado mejorado; rompe blindaje y sellos marcados | Sin energía; compromiso de animación mayor |
| Ataque aéreo | 10; descendente 15 | Un descendente hasta aterrizar; sin rebote infinito |
| Esquiva terrestre | Reposicionamiento | 0,30 segundos; invulnerabilidad inicial 0,10; recarga 0,55 |
| Dash Resonante | Cruza membranas y permite dash aéreo | Uno en aire hasta aterrizar; no cruza sólidos ordinarios |
| Contraataque | Niega un ataque marcado y abre vulnerabilidad | Ventana 0,12 segundos; fallo con recuperación 0,30 |
| Reflejo | Devuelve proyectiles señalados | Misma entrada y ventana del contraataque |
| Onda ofensiva | 30 en línea corta | 25 de Resonancia; no atraviesa paredes |
| Curación | Recupera 30 de vida | 40 de Resonancia; canaliza 0,9 segundos |

El cargado inicial interrumpe, pero no rompe el blindaje pesado del Guardián ni los sellos de exploración. Golpe de Ruptura añade esa propiedad. Así se evita que la mejora repita una función ya disponible.

### Economía de Resonancia

Un ataque físico que acierta concede 8 puntos, como máximo una vez por acción aunque toque varios enemigos. Un contraataque correcto concede 16 en lugar de los 8; no se suman ambas ganancias. Los enemigos invulnerables, objetos rompibles y objetivos de entrenamiento no producen energía.

Fuera de combate, tras 4 segundos sin amenazas activas, Nero recupera 3 puntos por segundo hasta un suelo de seguridad de 30, nunca hasta su máximo completo. El suelo permite activar herramientas, pero no financiar curaciones repetidas, que cuestan 40. Los checkpoints restauran vida y Resonancia por completo.

Los terminales obligatorios usan energía local. La reserva personal permite opciones y ventajas; no es una llave consumible que pueda bloquear la campaña. Los encuentros de jefe no permiten regeneración pasiva durante pausas breves entre fases.

La curación consume energía cuando se completa. Si se interrumpe, no cura ni cobra; sí pierde el tiempo invertido. Solo puede comenzar si hay al menos 40 puntos y falta vida. No hay consumibles curativos acumulables.

### Reglas de respuesta

El jugador puede cancelar la recuperación del primer y segundo golpe con esquiva una vez terminada la ventana de impacto. No puede cancelar libremente el tercer golpe, un cargado ejecutado o la recuperación de un contraataque fallido. Los tiempos exactos deben documentarse en datos de ataque.

Tras recibir daño hay 0,8 segundos de invulnerabilidad y retroceso controlado. No se acumulan varios impactos en el mismo instante. Los ataques imposibles de contraatacar usan silueta y señal distintas, además del color.

### Resonancia Máxima

Se obtiene en Ciudad Original. Consume 60 de Resonancia, dura 6 segundos y aumenta el daño físico un 25 %. No concede invulnerabilidad, no cura ni reduce los costes de exploración. Tiene una recarga de 20 segundos. Los ataques mantienen su ganancia normal de energía. Su función es explotar una oportunidad de daño, no sustituir una mejora de movilidad.

### Dificultad y accesibilidad

Modo Estándar como base de pruebas. Asistencias independientes: daño recibido al 75 % o 50 %, ventanas de respuesta ampliadas, duración de plataformas al 150 %, mantener acciones mediante alternancia y velocidad de juego reducida durante desafíos. Se pueden cambiar fuera de una secuencia de transición. No bloquean finales, coleccionables ni contenidos.

## 10 Progresión y mejoras

### Habilidades obligatorias

**Base conservada.** Se mantienen los ocho nombres del concepto. **Diseño propuesto.** Se concretan orden, diferenciación y puertas de acceso.

| ID | Habilidad y adquisición | Abre y enseña |
|---|---|---|
| H1 | Golpe de Ruptura, tras Excavador en Galerías | Sellos físicos; acceso a Ciudad Sumergida y secreto inicial del Refugio |
| H2 | Dash Resonante, tras Guardián del Puerto | Membranas marcadas; acceso al Bosque y atajo de Ciudad a Refugio |
| H3 | Ancla Temporal, tras Madre de las Raíces | Ascenso sostenido alimentado; acceso a Torres y rescate de testimonios |
| H4 | Salto Resonante, taller inferior de Torres | Segundo salto; circuito vertical hacia Arquitecto |
| H5 | Reflejo, tras Arquitecto | Receptores de proyectiles; apertura de Mar de Cristal |
| H6 | Eco Inverso, archivo central del Mar | Restablecer contrapeso; acceso a Ciudad Original y rutas opcionales |
| H7 | Resonancia Máxima, laboratorio N-0 de Ciudad Original | Herramienta de combate; su tutorial no es una puerta artificial |
| H8 | Forma Resonante, entrada del Horizonte | Recorrer conductos preparados en la región final; combina movilidad y esquiva |

H8 permite recorrer un conducto señalado durante un máximo de 1,2 segundos y termina en una salida fija. Fuera de ellos sigue usando las reglas de H2. No atraviesa cualquier muro, no permite vuelo libre y no consume energía en rutas obligatorias. Su coste narrativo no se confunde con el de Transformación.

La campaña conserva un orden principal para controlar aprendizaje e historia. La libertad procede de rutas internas, atajos, retornos y secretos. No se promete un mundo completamente abierto desde el comienzo.

H4 permite un segundo salto una vez por permanencia en el aire; H2, un dash aéreo. Ambos se restauran al aterrizar sobre una superficie válida, incluida una plataforma manifestada, pero no por recibir daño, atacar o abrir el mapa. Las arenas no colocan superficies que permitan repetir impactos descendentes sin respuesta del jefe.

### Mejoras permanentes

Cuatro mejoras de vida de +10 y cuatro de capacidad de Resonancia de +10, hasta 140 en cada barra. Orun las instala con materiales recuperados. Coste por nivel de cada línea: 20, 40, 60 y 80 piezas. Coste total de ambas líneas: 400 piezas. No se mejoran daño o velocidad con moneda para evitar que la dificultad dependa de repetir enemigos.

Las habilidades esenciales no se compran. Un jugador sin mejoras opcionales debe poder completar Estándar con dominio razonable. La prueba de cada jefe incluye esa condición.

### Retornos

El mapa registra barreras vistas con un icono de tipo, sin revelar automáticamente su recompensa. Obtener una habilidad actualiza esos iconos. Se recomienda al menos un retorno breve y útil por habilidad de exploración, evitando convertir cada región en una lista de puertas de colores.

## 11 Regiones y mapa

### Red principal

Refugio → Galerías → Ciudad Sumergida → Bosque Quieto → Torres del Cielo → Mar de Cristal → Ciudad Original → Horizonte.

Atajos permanentes: Ciudad Sumergida ↔ Refugio después de H2; Torres ↔ Galerías después de H4; Mar ↔ Ciudad Sumergida después de H6; Ciudad Original ↔ Bosque después de abrir el acceso interior. Ningún atajo permite saltar un requisito narrativo de la primera visita; se abre desde el lado avanzado.

El acceso final requiere derrotar a Mara y la autorización de cierre obtenida en su consola, además de las habilidades necesarias para llegar físicamente. Los tres nodos principales de Ciudad Sumergida, Bosque y Torres se conectan durante la ruta obligatoria; su sincronización inicia el despertar, sin depender de cuántos pulsos use el jugador.

### Inventario objetivo

| Región | Salas | Checkpoints | Combate principal | Función |
|---|---:|---:|---|---|
| Refugio de Ceniza | 6 | 2 | Centinela de Ceniza, minijefe | Enseñar y establecer vínculos |
| Galerías Hundidas | 9 | 2 | Excavador | Compromiso de ataque y maquinaria |
| Ciudad Sumergida | 10 | 3 | Guardián del Puerto | Alternancia de soportes y Veya |
| Bosque Quieto | 9 | 2 | Madre de las Raíces | Duración y consecuencias |
| Torres del Cielo | 10 | 3 | Arquitecto | Movilidad y lectura vertical |
| Mar de Cristal | 9 | 2 | Desafío de archivo, sin jefe nuevo | Contrastar información y Eco Inverso |
| Ciudad Original | 10 | 3 | Mara | Origen y preparación del desenlace |
| Horizonte | 9 | 2 | Horizonte | Síntesis de mecánicas y elección |
| Total | 72 | 19 | 6 jefes y 1 minijefe | Objetivo sujeto al prototipo |

Los checkpoints están incluidos dentro de las salas, no se suman como salas adicionales. Los sectores seguros y de historia cuentan también en el total. El último checkpoint queda antes de la batalla final.

### Refugio de Ceniza

Objetivo: recuperar el filtro y establecer por qué Nero sale. Geometría horizontal legible, siluetas domésticas y herramientas reparadas. No se usa una catástrofe total para obligar al jugador a avanzar: hay un problema urgente pero estabilizado por medios manuales.

Sala representativa: el conducto de agua tiene una escalera rota. Un terminal proyecta un peldaño durante 5 segundos; debajo hay suelo seguro. Después, el mismo principio permite rodear al minijefe. Atajo: compuerta manual que devuelve al taller. Secreto posterior: pared sellada que H1 abre y revela una mejora de suministros, sin información esencial oculta.

### Galerías Hundidas

Objetivo: recuperar el regulador y seguir la firma N-0. Maquinaria, cintas detenidas y depósitos. Agua superficial reduce velocidad en áreas puntuales; no exige un sistema de natación.

Sala representativa: dos ascensores alternan. El jugador alimenta uno con un terminal mientras el otro queda inmóvil. Un Devorador ocupa un ramal opcional, nunca la única fuente de energía de una ruta obligatoria. Excavador rompe un túnel que se convierte en paso permanente. Recompensa H1 y primer registro de Orun.

### Ciudad Sumergida

Objetivo: restaurar acceso al nodo portuario y conocer a Veya. Agua profunda es peligro de caída con restitución; no hay combate subacuático ni oxígeno. Los barrios visitables están drenados o tienen pasarelas.

Sala representativa: un mercado alterna soportes de edificios antiguos y restos actuales. Veya muestra un recorrido que para ella sigue siendo cotidiano. El jefe controla el puerto; derrotarlo entrega H2 y habilita el primer viaje rápido. El nodo conectado emite una señal que anuncia que otros sistemas se están despertando.

### Bosque Quieto

Objetivo: alcanzar un núcleo que conserva registros de evacuación y un testimonio relacionado con Veya. El bosque no está literalmente fuera del tiempo: algunos ciclos de crecimiento y movimiento quedan fijados por una instalación dañada.

Sala representativa: raíces mantienen una carga suspendida. Activar un recuerdo desplaza la raíz y abre un hueco; el recorrido enseña anticipación, todavía sin H6. La Madre se combate para desactivar su protocolo hostil. Al vencerla, Nero desconecta su cuerpo ofensivo y preserva el núcleo infantil en un contenedor; no destruye accidentalmente a los niños para producir culpa sin opción. H3 se obtiene del regulador estabilizado.

### Torres del Cielo

Objetivo: conseguir un trazado de mantenimiento hacia el archivo central. Los soportes parecen suspendidos, pero la ruta crítica utiliza estructuras estables y manifestaciones alimentadas. Las caídas no obligan a repetir toda la región.

H4 se obtiene antes del tramo difícil. La enseñanza empieza con una plataforma de aterrizaje amplia y después combina segundo salto, H2 y H3. Arquitecto reorganiza módulos durante su batalla. Al derrotarlo entrega H5 y confirma que N-0 fue una interfaz diseñada, sin revelar aún todas sus funciones. El puente de Lyra abre un atajo físico a Galerías.

### Mar de Cristal

Objetivo: identificar registros fiables y conseguir H6. Los cristales contienen versiones incompatibles. La mentira se detecta comparando señales observables, no adivinando la intención del guionista.

Desafío principal: tres cámaras muestran un mismo incidente. Un registro físico fechado y una geometría que no coincide permiten descartar dos versiones. Elegir mal reinicia esa cámara y añade un encuentro breve; no destruye pruebas ni bloquea el final. H6 libera un contrapeso y abre Ciudad Original. Aquí se confirma la muerte de Veya y aparece la orden de Orun.

### Ciudad Original

Objetivo: descubrir la creación de Nero y decidir si continuar hacia el núcleo. Parte de Asteria se conserva en manifestación controlada, pero hay personas repetidas y rutinas sin respuesta. No se afirma que todos esos habitantes sean conscientes como Veya.

El laboratorio entrega H7, explica la firma variable y permite ensayar una descarga local. Mara confronta a Nero con el riesgo de sincronización. Su combate ocurre en una estación de supresión. Tras derrotarla se abre un terminal seguro con aviso de revisión de misiones; el jugador puede regresar y preparar el tercer procedimiento.

### Horizonte

Objetivo: atravesar el sistema despierto, desactivar su defensa y resolver su destino. H8 se obtiene en la primera sala mediante el puerto de N-0 y se practica en dos recorridos seguros. Las siguientes salas combinan reglas existentes; no introducen nuevas excepciones de colisión.

Las regiones se mezclan visualmente en módulos cortos, pero la cámara mantiene una lectura consistente. Tras el jefe queda una plataforma estable donde se toma la decisión. No hay selección durante un ataque ni límite de tiempo oculto.

### Viaje rápido y puertas

Viaje rápido entre estaciones descubiertas, a partir del puerto. Solo se inicia desde una estación y fuera de combate. Permite volver desde Horizonte antes del jefe; entrar en la región final no elimina misiones.

Las puertas de un encuentro obligatorio se cierran después de que Nero esté en suelo seguro. Si un enemigo desaparece por error o queda fuera del área, el encuentro debe detectarlo y recuperar su estado; no se permite un bloqueo permanente de la partida.

## 12 Enemigos

**Base conservada.** Se mantienen los seis arquetipos y su contrajuego. **Diseño propuesto.** Cada enemigo tiene un repertorio pequeño y señales consistentes.

| Tipo | Vida y daño iniciales | Señal y patrón | Respuesta y límite |
|---|---|---|---|
| Acechador | 30; golpe 10 | Se agacha 0,45 s y salta | Esquivar o interrumpir; máximo tres juntos en ruta normal |
| Devorador | 40; golpe 8 y drenaje 15 | Abre un núcleo y traza un vínculo visible | Romper distancia o golpear; no drena a través de paredes |
| Guardián | 60; golpe 15 | Levanta escudo y prepara estocada 0,7 s | Rodear, contraatacar estocada o usar H1; blindaje frontal |
| Espectro | 25; golpe 10 | Silueta se condensa antes del ataque | Pulso lo materializa; puede evitarse hasta una ventana natural |
| Repetidor | 45; golpe 12 | Dos golpes y pausa siempre reconocible | Castigar pausa; variantes cambian ritmo con nueva señal |
| Fragmentado | 70; golpe 15 | Absorbe un cristal visible y cambia silueta | Dos configuraciones por encuentro, nunca selección ilimitada |

Los números son valores de prototipo. Se ajustan según duración efectiva del encuentro y precisión del jugador, sin cambiar señales para compensar estadísticas.

Las variantes se limitan inicialmente a una por arquetipo en regiones avanzadas. Cambian una propiedad: proyectil, dirección o interacción ambiental. No se cuentan recolores como enemigos nuevos. Los enemigos comunes reaparecen al descansar o morir; no producen moneda, de modo que no se necesita farmeo.

El Espectro nunca exige gastar energía para ser dañable indefinidamente: tiene una fase material natural. Pulso adelanta esa oportunidad. El Fragmentado no puede absorber un Eco narrativo o un personaje consciente durante el juego normal.

## 13 Jefes

### Reglas comunes

**Diseño propuesto.** Cada jefe tiene checkpoint próximo, introducción omitible tras verla y reinicio de arena determinista. Los ataques peligrosos se anuncian inicialmente entre 0,5 y 0,9 segundos. Ninguna fase requiere una habilidad que se obtiene como recompensa de ese mismo jefe.

El cambio de fase ocurre en umbrales de vida y termina la acción actual antes de activar la transición. La transición no daña por sorpresa. Los jefes no escalan automáticamente con las mejoras del jugador.

### Centinela de Ceniza

Minijefe de introducción, 140 de vida. Patrulla, prepara golpe frontal y queda vulnerable. La plataforma Eco permite pasar por encima, pero también puede esquivarse por el suelo. Enseña que una herramienta de exploración tiene utilidad táctica. No entrega habilidad permanente; permite recuperar el filtro.

### Excavador

Vida inicial 350. Fase 1: barrido de brazo y caída de rocas señaladas. Nero activa un elevador para alcanzar el núcleo expuesto. Fase 2 al 50 %: perforación lateral que abre una cavidad segura y un breve ataque de carga.

La maquinaria del entorno usa terminales alimentados. El jefe no exige H1. Tras caer se recupera su actuador para obtener Golpe de Ruptura. El primer sello está justo después, sin riesgo, para enseñar la habilidad. Derrotarlo detiene una rutina industrial inútil y abre el camino a la ciudad.

### Guardián del Puerto

Vida inicial 500. Alterna un cuerpo actual protegido y una silueta recordada vulnerable. La señal del cambio ocurre antes de que varíen las plataformas. Fase 2 al 50 %: añade un proyectil lento y alterna dos puntos de apoyo.

No requiere Reflejo ni Dash Resonante. El proyectil puede esquivarse con movimiento y salto inicial. H1 rompe una cobertura del escenario para crear una ruta adicional. Recompensa H2, estación portuaria y conexión del primer nodo.

### Madre de las Raíces

Vida inicial 650. Fase 1: raíces anuncian líneas de ataque desde el suelo. Fase 2 al 60 %: aparecen hasta dos semillas hostiles que exigen priorizar blancos. Fase 3 al 25 %: expone el regulador y reduce su desplazamiento.

Los Ecos de ramas duran lo suficiente sin H3. Usarlos permite atacar desde arriba; el suelo ofrece una alternativa más lenta. La victoria desarma el cuerpo, conserva el núcleo y permite instalar H3. Una escena breve muestra el registro infantil antes del combate y aclara después lo que protegía.

### Arquitecto

Vida inicial 800. Reorganiza tres módulos de arena con previsualizaciones. Las configuraciones se eligen de un conjunto cerrado que siempre incluye una zona segura. Fase 2 al 50 %: añade rayos con barrido anunciado mientras los módulos quedan fijos.

Examina H2, H3 y H4. Sus proyectiles aún no requieren reflejo: se esquivan. Tras vencerlo, entrega H5 como llave de mantenimiento. Su última declaración informa de la función de interfaz de Nero, dejando abierta la decisión para la que fue diseñado.

### Mara

Vida inicial 900. Fase 1: dispara sondas y corta temporalmente un Eco anunciado de la arena. Fase 2 al 65 %: coloca campos de supresión; siempre queda un sector físico utilizable. Fase 3 al 30 %: sobrecarga su dispositivo y ofrece ventanas de contraataque más amplias entre secuencias.

Sus cortes nunca eliminan el suelo bajo Nero sin el aviso de caducidad. La Resonancia personal no se vacía arbitrariamente; las sondas tienen vínculo y alcance visibles. H5 devuelve proyectiles señalados y H6 restablece una cobertura, pero siempre hay respuesta física a los ataques.

La victoria rompe el dispositivo de supresión. Mara queda herida, consciente y disponible para el diálogo final. No muere como consecuencia automática del combate.

### Horizonte

Vida inicial 1.200. Tres fases a 100 %, 65 % y 30 %. La primera combina dos patrones conocidos; la segunda modifica soportes; la tercera utiliza conductos de H8 y una ventana de ataque al núcleo. No se ejecutan simultáneamente todos los patrones de los jefes anteriores.

Cada fase usa un repertorio anunciado y probado en las salas previas. La dificultad procede de combinar decisiones, no de invalidar el aprendizaje. Derrotarlo desconecta sus defensas, no destruye el archivo. Por eso las tres decisiones siguen siendo posibles después del combate.

Al terminar, Nero entra en una escena estable. El Horizonte puede ofrecer su reconstrucción ideal, pero no obliga a repetir el combate por escucharla o rechazarla.

## 14 Trama y revelaciones

### Acto I El mundo que recuerda

Nero trabaja en Refugio y repara el filtro. La firma N-0 convierte el encargo en una búsqueda personal. Orun reconoce el código y lo oculta. Galerías muestra que los problemas del presente tienen causas concretas. La primera meta termina con el regulador recuperado y una ruta al puerto.

### Acto II La ciudad sumergida

Veya ayuda a Nero y demuestra voluntad propia. El Guardián impide reabrir el nodo. Al activarlo, se recibe una señal de sincronización y Mara advierte de su riesgo. Nero continúa porque el enlace conduce a su origen y sostiene servicios actuales, no porque ignore por completo la amenaza.

### Acto III El bosque quieto

Nero encuentra memorias ajenas que parecen propias. La Madre muestra que preservar puede significar proteger o encerrar. Se estabiliza el segundo nodo con consecuencias locales visibles. Veya empieza a notar discrepancias en su calendario.

### Acto IV Las torres del cielo

Lyra convierte una ruta temporal en un puente permanente. Arquitecto confirma que Nero fue construido como interfaz. Conectar el tercer nodo despierta una señal del núcleo y altera el cielo. El jugador recibe una explicación explícita de que se ha restablecido la comunicación global.

### Acto V El mar de cristal

La verificación de archivos establece que un recuerdo convincente puede ser falso. Se confirma la muerte de Veya y la responsabilidad de Orun. Nero deja de buscar cualquier biografía que encaje y empieza a exigir pruebas. H6 permite llegar al laboratorio original.

### Acto VI La ciudad original

Nero observa su creación y comprende la diferencia entre memoria vacía y ausencia de firma. Una descarga pequeña demuestra su capacidad y coste. Puede volver para completar las tres historias de preparación. Su objetivo cambia de «recuperar quién fui» a «decidir qué haré con lo que soy».

### Acto VII Mara

Mara intenta cerrar el acceso porque considera que Nero completará la restauración. Ambos comparten el diagnóstico de peligro, pero no la solución. La batalla es por el control del cierre. Al ganar, Nero obtiene acceso y tiempo para decidir; Mara presenta claramente la opción de apagado.

### Acto VIII El Horizonte

Nero supera las defensas y escucha la oferta de una identidad prefabricada. La elección no determina si es una persona auténtica: decide qué futuro acepta para él y para otros. Las escenas finales muestran consecuencias específicas, no solo un texto que califica al jugador.

### Entrega de información

Los hechos necesarios para comprender Archivo y Olvido están en la ruta principal. Las historias opcionales explican y habilitan Transformación. Los archivos secundarios enriquecen motivaciones, pero no esconden la única explicación de una regla obligatoria. Se puede volver a leer todo diálogo relevante en el diario.

## 15 Finales y consecuencias

### Condiciones comunes

**Base conservada.** Se mantienen restaurar, destruir y transformar. **Diseño propuesto.** El tercer final se denomina «Transformación» en la interfaz; se evita presentar de entrada una elección como moralmente correcta.

Archivo y Olvido siempre están disponibles tras vencer al Horizonte. Transformación aparece como procedimiento preparado únicamente si están completas las historias de Lyra, Orun y Veya y se ha realizado la prueba de descarga en Ciudad Original. Las condiciones se muestran en el diario con nombres de tareas, sin porcentaje secreto.

Antes de la batalla, el último checkpoint permite regresar. Después de vencer, el panel explica cada procedimiento y solicita una confirmación que describe su consecuencia irreversible dentro de ese desenlace. La partida conserva un guardado anterior para que el jugador pueda explorar otras opciones.

### Final I El Archivo

Nero sincroniza el núcleo y acepta una biografía creada. Asteria vuelve a manifestarse dentro del área de la red. No se reescribe mágicamente toda la historia del planeta. La infraestructura actual dentro de esa área queda subordinada a la versión elegida por el núcleo.

Veya continúa consciente, pero sus recuerdos nuevos empiezan a corregirse cuando no encajan en el archivo común. Lyra conserva sus mapas, aunque los caminos que abre vuelven a estados anteriores. Orun presencia la repetición del proyecto. Mara es contenida por la red y se niega a colaborar; su mantenimiento resonante continúa.

Nero obtiene pertenencia a costa de aceptar que el sistema complete y corrija su identidad. La última escena muestra a Veya repitiendo una conversación que antes había cambiado. La pérdida es la autonomía del presente, no una explosión inmediata que convierta la elección en una broma.

### Final II El Olvido

Nero ejecuta el apagado de emergencia. La red y los Ecos sostenidos por ella se extinguen. Los recuerdos personales y los documentos ordinarios permanecen. La civilización de Asteria se pierde como presencia material y como archivo resonante accesible; no se borra retroactivamente su existencia.

Veya deja de manifestarse. Si su historia se completó, queda su grabación; si no, quedan únicamente los testimonios ya recuperados. Mara muere al cesar la reparación que mantiene su organismo. Orun, envejecido de forma natural, sobrevive. Nero conserva el cuerpo y su memoria, pero el Resonador queda sin red operativa.

El apagado abrupto inutiliza servicios dependientes y destruye archivos que aún podían haberse exportado. Lyra y la comunidad organizan rutas manuales. Su misión completada reduce el aislamiento mostrado en el epílogo, sin cambiar el hecho principal. No se inventa una sociedad próspera inmediatamente después del corte.

### Final III Transformación

Nero utiliza el módulo de aislamiento de Orun, el trazado de descarga de Lyra y el procedimiento de exportación probado con Veya. Primero se extraen registros legibles a soportes ordinarios; después Nero recibe temporalmente la carga de control y la distribuye por los canales preparados; por último, rompe la sincronización que permitía manifestar materia.

No absorbe millones de vidas como personalidades permanentes ni se convierte en un nuevo dios. Su interfaz se destruye y pierde la capacidad de resonar. Conserva sus recuerdos biológicos, relaciones y responsabilidad. Los registros exportados son incompletos: contienen historia y conocimiento, no copias conscientes de todos los habitantes.

Veya se despide por decisión propia y deja de manifestarse. Su voz grabada permanece, sin sustituirla como persona. Mara muere después de ayudar a verificar el cierre. Orun vive para entregar su testimonio. Lyra utiliza rutas e instrucciones preservadas para reconstruir servicios con tecnología ordinaria.

Este final preserva más conocimiento y reduce el colapso de servicios respecto al apagado abrupto, pero no evita la pérdida de quienes dependían materialmente de los Ecos. La última escena muestra a Nero reparando algo sin poder invocar su versión pasada. Dice: «Recordar no significa regresar».

### Matriz de consecuencias

| Elemento | Archivo | Olvido | Transformación |
|---|---|---|---|
| Manifestaciones | Continúan bajo sincronización | Se extinguen abruptamente | Se extinguen mediante cierre gradual |
| Historia almacenada | Accesible pero corregida por el núcleo | Se pierde salvo registros previos | Exportación parcial y verificable |
| Nero | Acepta identidad impuesta y enlace activo | Vive sin red utilizable | Vive con interfaz destruida |
| Veya | Continúa bajo pérdida progresiva de autonomía | Desaparece; legado depende de su misión | Desaparece con despedida y relato propio |
| Mara | Contenida y mantenida por la red | Muere | Muere tras colaborar en el cierre |
| Orun | Ve repetirse el proyecto | Sobrevive al apagado | Sobrevive y documenta su responsabilidad |
| Comunidades | Dependencia y presente restringido | Adaptación difícil y servicios perdidos | Transición preparada, todavía costosa |

### Repetición de finales

Los epílogos no son un mundo jugable persistente. «Continuar» carga el punto previo al jefe y conserva un registro separado de finales vistos. Así se pueden terminar misiones o elegir otra opción sin fingir que los Ecos reaparecieron después de apagarlos. No hay Nueva Partida Plus en el alcance inicial.

## 16 Secretos y economía

### Contenido opcional objetivo

**Diseño propuesto, ajustable.** 12 fragmentos históricos breves, 8 hallazgos personales y 16 depósitos de materiales distribuidos por las ocho regiones. Los objetos necesarios para las tres misiones se identifican por nombre y no dependen de recoger todos los coleccionables.

Los 8 hallazgos personales incluyen los cuatro conceptos originales: Sala Cero, nombre de Veya, registros de Orun y primera memoria. Los restantes desarrollan la vida actual del Refugio, las rutas de Lyra y los costes de Mara. Cada texto debe aportar un dato o una perspectiva, no repetir la exposición principal.

### Los cuatro secretos del concepto

- **Sala Cero:** conserva el primer dibujo hecho por Nero durante una prueba de asociación anterior a la catástrofe. Demuestra una elección simple, no una infancia perdida. Es opcional.
- **El nombre de Veya:** revela que el nombre surgió de una historia compartida dentro del barrio resonante. Veya lo elige conscientemente después de conocerlo. Su identidad actual no queda invalidada. Es parte de su historia.
- **Registros de Orun:** muestran la orden que cumplió y la evacuación que ayudó a abrir. Son componentes de su misión, accesibles por rutas señaladas.
- **La primera memoria:** muestra a Mara llevando N-0 a la cápsula. La frase de propósito es «Podrás abrirlo. También tendrás que poder cerrarlo». La ruta principal presenta el fragmento necesario; la versión completa opcional añade su vacilación.

### Materiales recuperados

Objetivo total de 600 piezas únicas: 200 repartidas en recompensas de la ruta principal y 400 en depósitos y encargos. Las dos líneas completas de mejoras cuestan 400. Los enemigos reaparecidos no conceden piezas. Las piezas no se pierden al morir y no hay compras irreversibles que impidan obtener habilidades esenciales.

Los depósitos y recompensas usan identificadores persistentes para impedir cobros duplicados. La interfaz muestra coste, mejora y resultado antes de confirmar. No existe límite de inventario ni necesidad de vender objetos narrativos.

Distribución cerrada de las 600 piezas: reparar el filtro entrega 30; Centinela entrega 20; Excavador, Guardián del Puerto, Madre, Arquitecto y Mara entregan 30 cada uno. Esas recompensas suman 200 en la ruta principal. Los 16 depósitos contienen 20 cada uno, sumando 320. Las misiones de Lyra, Orun y Veya entregan 30, 30 y 20 respectivamente, sumando 80. El jefe final no entrega moneda porque la campaña continúa desde un guardado previo.

### Catálogo de hallazgos y depósitos

Los ocho hallazgos personales se asignan a ubicaciones concretas: Sala Cero en CO04; nombre de Veya en CS10; registros de Orun, como colección de GH03 y MC07; primera memoria ampliada en CO04; cartas del Refugio en RC02; primer plano de Lyra en TC08; informe de Mara en CO07; herramientas del primer trabajo de Nero en RC06. Una colección con dos piezas cuenta como un hallazgo completo cuando se reúnen ambas.

Los doce fragmentos históricos: oficio del agua en RC03; turno de mantenimiento en GH02; cierre industrial en GH07; mercado antiguo en CS02; inundación contemporánea en CS06; evacuación botánica en BQ04; norma de construcción en TC06; versión oficial en MC02; rectificación en MC04; vida cotidiana de Asteria en CO02; financiación de Horizonte en CO05; primeras voces del núcleo en HZ06. Son lecturas o escenas breves, sin condiciones secretas de final.

Los dieciséis depósitos se colocan en alcobas de RC04, RC06, GH02, GH05, CS06, CS10, BQ03, BQ05, TC03, TC04, MC04, MC08, CO02, CO04, HZ04 y HZ05. Las alcobas están dentro de las 72 salas. Cada una exige observación o una aplicación opcional de habilidades; no duplica el premio del objeto narrativo cercano. Los depósitos finales se pueden llevar a Orun antes de la batalla mediante el viaje de retorno.

### Diario y finalización

El diario separa hechos confirmados, hipótesis de Nero y tareas. Se actualiza cuando una prueba contradice una interpretación. El mapa indica secretos descubiertos; una opción permite mostrar cuántos quedan por región después de llegar a Ciudad Original, sin revelar la solución exacta.

## 17 Dirección visual sonido e interfaz

### Arte y cámara

**Base conservada.** Pixel art, ruinas tecnológicas y naturaleza; presente desgastado frente a Ecos luminosos.

**Diseño propuesto.** Resolución de diseño 320 × 180, tiles de 16 × 16 y escalado entero con bandas cuando sea necesario. Personaje de referencia dentro de una caja visual de aproximadamente 24 × 32; su colisión se ajusta a la jugabilidad y no ocupa todo el dibujo. Se debe probar legibilidad antes de producir el catálogo completo.

La cámara sigue a Nero con zona muerta, anticipación horizontal moderada y límites de sala. No cambia de escala durante una secuencia de plataformas precisa. Las arenas amplias usan composición propia antes que alejar tanto la cámara que los avisos de ataque sean ilegibles.

Las colisiones no cambian por el temblor visual. Efectos de sacudida, destellos y distorsión se pueden reducir o desactivar. Las bandas decorativas del pasado no deben parecer suelo utilizable.

### Gramática visual

- Eco activable: contorno discontinuo y símbolo de conexión.
- Eco activo: superficie sólida legible y brillo contenido.
- Caducidad: fragmentación creciente, pulso y señal sonora.
- Archivo narrativo: icono de escucha, sin contorno de plataforma.
- Ataque contrarrestable: gesto y marca específica, además del color.
- Ataque no contrarrestable: silueta amplia y aviso distinto.

Cada región cambia material y silueta; las señales funcionales conservan su significado. El Archivo final puede verse hermoso y a la vez mostrar repetición y pérdida de libertad, sin depender de volver todo rojo para indicar peligro moral.

### Sonido y música

Se mantienen las familias instrumentales del concepto. Galerías añade percusión metálica, motores filtrados y ritmos incompletos. El motivo de Nero empieza como una frase sin resolver y se transforma según el final.

Objetivo inicial de producción: 8 ambientes regionales, 8 bases musicales exploratorias, 6 temas de jefe y variaciones de epílogo derivadas de motivos existentes. Son objetivos que pueden reducirse mediante arreglos compartidos. No se presupone doblaje completo; el alcance base usa texto, sonidos breves y voces ambientales tratadas.

Los sonidos de ataque, caducidad y daño tienen prioridad sobre la música. Controles separados de volumen para música, efectos y voces. Subtítulos para toda información verbal y opción de señales visuales equivalentes para avisos sonoros esenciales.

### Interfaz

HUD: vida, Resonancia, coste contextual y estado de recarga de Máxima cuando se obtiene. Los indicadores de plataformas aparecen cerca del objeto, sin obligar a leer la esquina de la pantalla durante un salto.

Mapa: salas visitadas, puertas observadas, estaciones, atajos y marcadores colocados por el jugador. Diario: misiones, evidencias y controles. Menú: continuar, cargar ranura, ajustes, volver al título y salir con aviso si no se puede guardar el estado actual.

Texto ampliable, reasignación completa, iconos de mando correctos y opción de mantener o alternar Ancla. No usar combinaciones rápidas de pulsaciones como requisito narrativo. Español como idioma de escritura inicial; todos los textos se almacenan con claves para permitir traducción posterior.

## 18 Apertura y primera hora

### Prólogo revisado

**Base conservada.** Cámara antigua, mujer sin rostro visible, N-0, memoria vacía y despertar siglos después.

**Diseño propuesto.** Se conserva la secuencia, pero se separa explícitamente del inicio de campaña. Tras «No puedo», aparece una transición breve: «Dos años después». Nero llega al Refugio con una pieza recuperada y Orun comenta una reparación habitual. Esto establece su oficio sin pedir al jugador que imagine cuándo lo aprendió.

La escena de la cápsula puede durar alrededor de 60 a 90 segundos y es omitible. Presenta la existencia de un proyecto; el misterio posterior se centra en su propósito, responsabilidad y libertad. La identidad de Mara se confirma más tarde mediante una prueba, no únicamente porque una voz suene parecida.

### Secuencia de enseñanza

1. Entregar la pieza: movimiento e interacción en zona segura.
2. Comprobar el filtro: primer Pulso con energía local, plataforma sobre suelo sin peligro.
3. Recuperar una válvula: salto, ataque básico y enemigo aislado.
4. Abrir el conducto: curación junto a checkpoint y explicación del coste.
5. Vencer al Centinela: aplicar esquiva y plataforma opcional de combate.
6. Volver al taller por atajo: reparación del filtro y aparición de la señal N-0.
7. Hablar con Lyra y Orun: objetivo de Galerías, mapa inicial y primeras discrepancias.

La primera hora objetivo incluye la apertura, Refugio y parte de Galerías. No se fuerza a completar el jefe en un tiempo concreto. Los mensajes de tutorial aparecen una vez, se pueden revisar y no bloquean el control durante un peligro.

### Motivación inmediata

Nero tiene una tarea comprensible antes de recibir una explicación del mundo. El primer Eco resuelve un problema visible. La primera referencia a N-0 llega cuando el jugador ya ha usado el Resonador y puede entender por qué su reacción es extraña.

## 19 Arquitectura de Godot y producción

### Base técnica

**Base conservada.** Proyecto modular y prototipo pequeño antes de ampliar.

**Diseño propuesto.** Elegir una versión estable concreta de Godot 4 al iniciar el repositorio y mantenerla durante el primer prototipo. La versión exacta y el renderizador deben registrarse después de comprobar hardware objetivo y exportación. No se fija una versión menor por suponer que será la apropiada para todo el proyecto.

Usar CharacterBody2D para Nero y actores móviles; escenas de sala con TileMapLayer para geometría; objetos resonantes como escenas independientes; recursos de datos para ataques, habilidades y patrones. AnimationPlayer controla clips; AnimationTree solo donde la combinación de animaciones justifique su complejidad. Las animaciones no son la única autoridad de la lógica de daño.

### Responsabilidades

| Sistema | Posee | No debe decidir |
|---|---|---|
| Player | Movimiento, estado de acción y lectura de entradas | Requisitos de finales o cambios de misiones |
| Combat | Impactos, daño, invulnerabilidad y respuestas | Progreso persistente de regiones |
| Echo | Condición, manifestación, coste y colisión de cada Eco | Qué final es moralmente preferible |
| Enemy y Boss | Estados y patrones del actor | Guardar directamente archivos de partida |
| World | Salas, puntos seguros, puertas y transiciones | Inventar recompensas al recargar |
| Progress | Habilidades, puertas, misiones y decisiones | Dibujar interfaz o animaciones |
| Save | Serializar y restaurar datos validados | Reanudar a mitad de una física transitoria |
| Dialogue | Líneas, condiciones y eventos de conversación | Aplicar daño o mover plataformas por su cuenta |
| Map y UI | Presentación de información disponible | Cambiar reglas de consumo |
| Audio | Música, ambientes y prioridades de sonido | Activar por sí solo una fase de jefe |

Evitar un único script global que contenga toda la aventura. Los cambios importantes emiten eventos con identificadores; el sistema de progreso registra consecuencias. Las escenas no buscan nombres de nodos arbitrarios en otras salas.

### Contrato de un Eco

Datos mínimos: identificador estable, región, condición persistente, tipo, fuente de energía, alcance, coste, duración, extensión máxima, estado presente, estado recordado, política de ocupación, regla de reinicio y eventos asociados. Un objeto con Eco Inverso define además sus dos estados preparados y ruta de transición.

La autoridad de activación comprueba objetivo, energía y espacio libre antes de modificar el mundo. El cobro y la activación se confirman juntos. Si se cancela por colisión o cambio de sala, no se cobra una activación inexistente. Al pausar no avanza ningún temporizador de juego.

### Guardado y recuperación

Tres ranuras manuales de campaña con autoguardado. Se guarda al descansar, recoger un objeto único, abrir una puerta persistente, terminar una conversación con consecuencia, comprar una mejora o derrotar un jefe. Cada operación persistente se confirma de forma indivisible.

Datos: versión del formato, ranura, checkpoint de reaparición, habilidades, capacidad máxima, moneda, objetos únicos, puertas, jefes, misiones, evidencias, preferencias y finales vistos. No se guardan posiciones de proyectiles ni el segundo exacto de una plataforma temporal.

Al cargar, Nero aparece en el último checkpoint registrado con vida y Resonancia completas; los avances únicos posteriores ya confirmados permanecen. Salir durante un jefe reinicia ese encuentro. Las opciones explican esta regla antes de salir; no prometen reanudar en la posición exacta.

Escritura a archivo temporal y reemplazo solo tras validación; conservar una copia anterior recuperable. Si falla el guardado se informa sin cerrar la partida. Las versiones futuras necesitan migración explícita o un mensaje de incompatibilidad, nunca borrar silenciosamente la ranura.

### Muerte y checkpoints

Morir no pierde piezas, habilidades ni coleccionables. Reaparece en el checkpoint con recursos completos. Enemigos comunes y desafíos transitorios se reinician; jefes derrotados y atajos abiertos permanecen. Un checkpoint no respawnea enemigos hasta que la pantalla confirme el descanso, evitando activaciones involuntarias.

### Rendimiento y herramientas internas

Objetivo provisional: 60 fotogramas por segundo en el equipo mínimo que se determine durante el prototipo. Limitar efectos simultáneos, luces y entidades activas por sala según medición. No prometer requisitos de hardware antes de medir una escena representativa exportada.

Herramientas mínimas: inspector de estado de Eco, visualizador de colisiones y puntos seguros, salto a sala de pruebas, reinicio de jefe, panel de requisitos de final y validador de identificadores duplicados. Las herramientas de depuración quedan desactivadas en la versión distribuida.

### Etapas y entregables

**Etapa 1 Prueba de reglas.** Una sala gris con movimiento, Pulso, caducidad, recurso, colisiones y recuperación. Aceptación: no hay bloqueo al quedarse sin energía ni al desaparecer una plataforma.

**Etapa 2 Demostración integrada.** Fragmento de 6 salas representativas del Refugio y acceso industrial, un enemigo, Centinela, checkpoint, guardado, diálogo, sonido y arte de referencia. Debe mostrar exploración, combate y un atajo, no solo una secuencia lineal de pruebas.

**Etapa 3 Ruta completa en geometría simple.** Las 8 regiones y los accesos funcionan con recursos provisionales. Se pueden obtener habilidades, llegar a cada jefe y activar los tres finales mediante sus condiciones reales. Los arcos opcionales ya tienen estados y pasos.

**Etapa 4 Producción de contenido.** Sustituir recursos provisionales por arte, animación, audio y texto definitivo por región. No dar por terminada una región sin comprobar retorno con habilidades posteriores.

**Etapa 5 Integración y cierre.** Equilibrio, accesibilidad, guardados, exportaciones, pruebas con jugadores y revisión completa de finales. Se congela contenido antes de la corrección final.

Las fechas se calculan después de medir la demostración integrada: tiempo real por sala, enemigo, animación y escena. El documento no asigna semanas ficticias sin conocer al equipo.

### Riesgos de producción

Mayor riesgo: combinaciones de Ecos y colisiones. Mitigación: estados preparados y límites por sala. Segundo: volumen de arte y animación. Mitigación: catálogo temprano, módulos reutilizables y variantes limitadas. Tercero: consecuencias narrativas inconsistentes. Mitigación: estados explícitos de misiones y matriz de finales. Cuarto: demasiadas acciones. Mitigación: enseñanza gradual, entradas contextuales y pruebas de mando.

## Anexo A Contrato para diseñar una sala

Cada sala debe indicar ID, región, función, entradas y salidas, habilidades mínimas, objetivo, geometría segura, peligros, enemigos, Ecos, energía disponible, recompensa, persistencia, punto de recuperación y vínculo narrativo. No se acepta una sala definida solo por su aspecto.

### Ejemplo completo GH04 Elevador sin operario

Región: Galerías. Acceso desde GH03; salida a GH05 y retorno a GH03. Requiere solo habilidades iniciales. Objetivo: cruzar un pozo mediante un elevador recordado. Terminal alimentado junto a la entrada; plataforma activa durante 5 segundos; el recorrido probado debe permitir llegar en 3 segundos o menos con margen normal.

El fondo del pozo es peligro de escenario, no una sala inaccesible. Caer resta 10 de vida y coloca a Nero sobre el rellano inicial. Un Acechador está en el rellano de salida y solo detecta al jugador cuando ha aterrizado. La sala no combina la primera activación con daño inevitable.

Un interruptor al final baja una escalera física de forma permanente. Después de activarla, el retorno no exige repetir la plataforma. El cambio usa el ID GH04_ESCALERA y se guarda inmediatamente. Hay un archivo opcional que muestra la antigua rutina de los trabajadores; no entrega Resonancia ni moneda repetible.

Pruebas: cruzar con energía cero; pausar a mitad del trayecto; dejar caducar; morir; cargar tras abrir la escalera; volver desde GH05; entrar con H2 y H4; activar con un enemigo sobre el volumen de aparición. Ninguna condición debe invalidar el retorno.

## Anexo B Pruebas de aceptación

| Área | Prueba | Resultado esperado |
|---|---|---|
| Recursos | Llegar a un bloqueo obligatorio con Resonancia cero | Terminal local o ruta física permite progresar |
| Manifestación | Activar un sólido ocupado | Previsualiza, espera y no cobra todavía |
| Caducidad | Permanecer sobre una plataforma que termina | Aviso, caída normal y recuperación definida |
| Pausa | Abrir mapa durante un Eco | Tiempo detenido sin reinicio ni extensión accidental |
| Combate | Recibir impactos simultáneos | Un daño válido y ventana de invulnerabilidad |
| Drenaje | Devorador junto a ruta principal | No elimina la única posibilidad de avanzar |
| Progresión | Visitar cada acceso con habilidades previas | Ningún jefe exige su propia recompensa |
| Retorno | Volver con H6 a una región inicial | No romper puertas, cámaras ni eventos completados |
| Guardado | Cerrar tras recoger un objeto único | Objeto y recompensa persisten una sola vez |
| Fallo de escritura | Interrumpir actualización de guardado en prueba | Copia anterior recuperable y aviso comprensible |
| Muerte | Morir tras abrir un atajo | Atajo permanece; estados transitorios se reinician |
| Historia | Posponer conversación con Orun | Se puede retomar sin perder la tercera ruta |
| Finales | Faltar una condición de Transformación | Diario identifica el paso pendiente; otros finales disponibles |
| Finales | Completar las tres historias y prueba de descarga | Opción Transformación visible después del jefe |
| Continuar | Cargar después de un epílogo | Punto anterior al jefe y final visto registrado |
| Accesibilidad | Usar asistencias y reasignar controles | Toda la campaña y los finales siguen disponibles |

### Observación con jugadores

En las primeras pruebas, observar si el jugador identifica un Eco interactuable, predice su caducidad, entiende por qué no puede activar algo y explica con sus palabras la diferencia entre recuerdo y manifestación. Registrar dónde se atasca sin intervenir inmediatamente.

No considerar validada una mecánica porque su autor puede superarla. Separar problemas de comprensión, destreza, cámara y errores de implementación. Ajustar primero señal y geometría antes de aumentar recursos para ocultar el problema.

## Anexo C Decisiones que sustituyen ambigüedades del concepto

| Tema | Decisión de esta versión | Motivo |
|---|---|---|
| Despertar y oficio | Prólogo en año 298; campaña dos años después | Conserva ambas escenas sin contradicción |
| Orun | Suspensión hasta año 250 y envejecimiento posterior | Explica participación antigua y edad actual |
| Memoria de Nero | Memoria biológica normal y firma resonante no indexable | Separa identidad, amnesia inicial y regla final |
| Veya | Muerte contemporánea en año 264 y ancla que aprende | No necesita haber vivido en Asteria |
| Borrado de Ecos | No borra causalidad ni registros ordinarios | Permite consecuencias comprensibles y conservación histórica |
| Despertar del núcleo | Conexión de tres nodos de historia | Evita castigar en secreto cada uso de la mecánica |
| Tercer final | Exportación parcial, descarga y pérdida de interfaz | Explica el procedimiento y conserva su coste |
| Madre de las Raíces | Desarme del cuerpo y preservación del núcleo | Evita imponer una atrocidad sin agencia ni aviso |
| Economía | Materiales únicos; mejoras de capacidad | Evita repetición obligatoria y farmeo |
| Agua | Peligro de escenario y zonas superficiales | Evita añadir natación y combate acuático al alcance inicial |
| Posfinal | Regreso al guardado anterior | Mantiene coherencia con la extinción de los Ecos |

Estos cambios constituyen una propuesta autoral coherente. Si se modifica uno, revisar sus dependencias antes de implementar: por ejemplo, permitir que Nero genere un Eco personal obliga a reescribir su función en Transformación.

## Anexo D Glosario

**Eco:** huella física capaz de conservar y, bajo ciertas condiciones, manifestar información del pasado.

**Manifestación:** aparición temporal con efectos físicos; no equivale a un viaje temporal.

**Resonancia:** energía operativa que utiliza Nero para herramientas y técnicas personales.

**Resonador:** herramienta y arma que sincroniza la firma de Nero con soportes compatibles.

**Ancla:** soporte que mantiene un Eco; Ancla Temporal es la habilidad que prolonga una manifestación, no un personaje ni un nuevo recurso.

**N-0:** designación original de Nero como interfaz de la Red Horizonte.

**Nodo:** instalación regional que conecta y estabiliza soportes.

**Archivo ordinario:** información legible sin manifestación resonante, como documentos y grabaciones convencionales.

**Checkpoint:** lugar que registra reaparición, permite descanso y restaura recursos.

**Demostración integrada:** fragmento pequeño que reúne la calidad y los sistemas representativos del juego final antes de ampliar contenido.

## Anexo E Referencias técnicas

Las siguientes fuentes oficiales respaldan capacidades del motor. La arquitectura, el contenido y los valores de equilibrio de este documento son decisiones de diseño, no recomendaciones atribuidas a Godot.

- CharacterBody2D: https://docs.godotengine.org/en/stable/classes/class_characterbody2d.html
- TileMapLayer: https://docs.godotengine.org/en/stable/classes/class_tilemaplayer.html
- Organización del proyecto: https://docs.godotengine.org/en/stable/tutorials/best_practices/project_organization.html
- Recursos de datos: https://docs.godotengine.org/en/stable/tutorials/scripting/resources.html
- AnimationTree: https://docs.godotengine.org/en/stable/tutorials/animation/animation_tree.html
- Guardado de partidas: https://docs.godotengine.org/en/stable/tutorials/io/saving_games.html

La primera revisión posterior al prototipo debe registrar qué reglas funcionaron, qué valores cambiaron y qué contenido se recortó. El diseño queda listo para convertirse en tareas de implementación cuando cada sala y encuentro tenga un responsable y criterios de aceptación derivados de estos contratos.

## Anexo F Inventario de las 72 salas

Este inventario fija función y conexiones de referencia, no geometría definitiva. Las filas consecutivas de cada región forman la ruta principal salvo donde se indica «ramal». Un ramal vuelve a la sala de la que parte y nunca contiene una habilidad obligatoria. CP identifica los 19 checkpoints; VF identifica una estación de viaje rápido. Las compuertas de atajo se abren desde el extremo avanzado y quedan permanentes.

### Refugio de Ceniza

| ID | Sala | Función y conexiones especiales |
|---|---|---|
| RC01 | Plaza del depósito | CP y VF; inicio de campaña y retorno del puerto |
| RC02 | Taller de Orun | Mejoras, misión de Orun; retorno directo a RC01 |
| RC03 | Canal del filtro | Primer Eco; desde RC01 hacia RC04 |
| RC04 | Patio de herramientas | Primer Acechador y práctica de ataque |
| RC05 | Cámara del Centinela | Minijefe y recuperación del filtro; abre regreso a RC01 |
| RC06 | Puesto de salida | CP; acceso a GH01; ramal sellado interno para retorno con H1 |

RC02 es un ramal seguro de RC01. El flujo inicial es RC01 → RC03 → RC04 → RC05 → RC01 → RC06. El secreto de H1 ocupa una alcoba de RC06 y no añade una sala al total.

La salida de RC06 depende de que el filtro esté reparado: alimenta el cierre de seguridad del conducto industrial. El jugador puede ver la puerta y su explicación desde el principio; no puede omitir el tutorial saliendo directamente a Galerías.

### Galerías Hundidas

| ID | Sala | Función y conexiones especiales |
|---|---|---|
| GH01 | Boca industrial | CP; llegada desde RC06 |
| GH02 | Cintas inmóviles | Movimiento y primer Devorador en un lateral evitable |
| GH03 | Archivo de evacuación | Primer registro de Orun; conecta con GH04 |
| GH04 | Elevador sin operario | Ejemplo del anexo A; escalera de retorno persistente |
| GH05 | Depósito de válvulas | Primer hito de Lyra; ramal interno de materiales |
| GH06 | Estación de inspección | CP y VF; recibe atajo de TC08 |
| GH07 | Frente de perforación | Preparación del patrón del Excavador |
| GH08 | Pozo del Excavador | Jefe; entrega actuador H1 |
| GH09 | Sello de salida | Enseñanza de H1; acceso a CS01 |

### Ciudad Sumergida

| ID | Sala | Función y conexiones especiales |
|---|---|---|
| CS01 | Muelle seco | CP; entrada desde GH09 |
| CS02 | Mercado superpuesto | Enseña alternancia de soportes |
| CS03 | Casa de Veya | Primer encuentro; ramal desde CS02, vuelve a CS02 |
| CS04 | Calle de las válvulas | Ruta principal desde CS02; primer testimonio |
| CS05 | Estación portuaria | CP y VF; viaje rápido se habilita tras el jefe |
| CS06 | Almacén anegado | Combate y plataformas con suelo de recuperación |
| CS07 | Aduana antigua | Preparación de alternancia del Guardián |
| CS08 | Dársena del Guardián | Jefe y H2; conecta primer nodo |
| CS09 | Compuerta exterior | CP; ensayo de H2; acceso a BQ01 y atajo a RC01 |
| CS10 | Archivo del barrio | Ramal desde CS05; legado de Veya y llegada del atajo MC08 |

### Bosque Quieto

| ID | Sala | Función y conexiones especiales |
|---|---|---|
| BQ01 | Límite de raíces | CP; entrada con H2 desde CS09 |
| BQ02 | Claro suspendido | Movimiento de raíces mediante Eco básico |
| BQ03 | Sendero repetido | Repetidor y lectura de ciclos |
| BQ04 | Refugio infantil | Anticipa la función de la Madre y segundo testimonio |
| BQ05 | Desvío de cortezas | Ramal de BQ04; materiales y retorno posterior con H6 |
| BQ06 | Estación botánica | CP y VF; ruta principal desde BQ04; recibe CO09 |
| BQ07 | Jardín defensivo | Preparación de líneas de raíces |
| BQ08 | Núcleo de la Madre | Jefe, preservación del núcleo y H3; segundo nodo |
| BQ09 | Ascensor de dosel | Enseña H3 con energía local; salida a TC01 |

### Torres del Cielo

| ID | Sala | Función y conexiones especiales |
|---|---|---|
| TC01 | Base de mantenimiento | CP; entrada desde BQ09 |
| TC02 | Taller aéreo | H4 y enseñanza segura |
| TC03 | Escalera quebrada | Práctica de segundo salto y H2 |
| TC04 | Cámara de contrapesos | H3 combinado con movilidad |
| TC05 | Descanso del vigía | CP y VF |
| TC06 | Galería de módulos | Previsualización de cambios de arena |
| TC07 | Cámara del Arquitecto | Jefe y H5; tercer nodo y despertar anunciado |
| TC08 | Puente de Lyra | Segundo hito de su misión; atajo a GH06 |
| TC09 | Estación superior | CP; descanso tras conexión global |
| TC10 | Receptor del cielo | Prueba segura de H5; acceso a MC01 |

### Mar de Cristal

| ID | Sala | Función y conexiones especiales |
|---|---|---|
| MC01 | Orilla de reflejos | CP; entrada desde TC10 |
| MC02 | Testimonio primero | Presenta la versión inicial del incidente |
| MC03 | Testimonio segundo | Contradicción verificable; registro de Veya |
| MC04 | Testimonio tercero | Prueba física que permite comparar versiones |
| MC05 | Cámara de contraste | Resolución del desafío; otorga H6 |
| MC06 | Campamento de archivo | CP y VF |
| MC07 | Orden firmada | Registro final de Orun y tercer testimonio de Veya; ramal de MC06 |
| MC08 | Conducto de retorno | H6 abre atajo a CS10; ramal de MC06 |
| MC09 | Contrapeso original | Ruta principal desde MC06; H6 abre CO01 |

### Ciudad Original

| ID | Sala | Función y conexiones especiales |
|---|---|---|
| CO01 | Puerta de Asteria | CP; entrada desde MC09 |
| CO02 | Avenida conservada | Contrasta rutinas repetidas con habitantes conscientes |
| CO03 | Laboratorio N-0 | Origen, H7 y ensayo de descarga |
| CO04 | Sala Cero | Ramal de CO03; dibujo opcional y memoria ampliada |
| CO05 | Archivo de servicios | Planos finales de Lyra; ruta principal desde CO03 |
| CO06 | Estación de conservación | CP y VF; punto de reunión para preparar misiones |
| CO07 | Línea de supresión | Anticipa herramientas de Mara |
| CO08 | Cámara de Mara | Jefe y autorización de cierre |
| CO09 | Patio de transición | CP; atajo a BQ06 y acceso final a través de CO10 |
| CO10 | Terminal de decisión | Resume requisitos y consecuencias; puerta a HZ01 |

### Horizonte

| ID | Sala | Función y conexiones especiales |
|---|---|---|
| HZ01 | Puerto de interfaz | CP y VF; H8 y regreso a CO10 |
| HZ02 | Conducto de entrada | Primera práctica segura de H8 |
| HZ03 | Bucle de mantenimiento | Segunda práctica y combinación con H4 |
| HZ04 | Recuerdo industrial | Síntesis de maquinaria y combate |
| HZ05 | Recuerdo del bosque | Síntesis de duración y desplazamiento |
| HZ06 | Memoria imposible | Oferta anticipada de infancia; encuentro breve |
| HZ07 | Antesala del núcleo | CP; último guardado y retorno disponible |
| HZ08 | Defensa del Horizonte | Jefe final; derrota desactiva defensas |
| HZ09 | Plataforma de cierre | Selección informada de final, sin combate |

## Anexo G Estados de misiones y producción de contenido

### Reglas de las misiones

Las misiones usan estados separados: no conocida, activa, pruebas completas y resuelta. Recoger un objeto antes de aceptar una misión conserva la evidencia y actualiza el estado al hablar. Ningún diálogo de tono bloquea permanentemente una misión. Las conversaciones de resolución se pueden realizar en estaciones de reunión mediante una escena breve; no se exige perseguir a un personaje entre regiones.

| Misión | Condiciones de resolución | Estado persistente y efecto |
|---|---|---|
| Rutas del mañana | GH05 inspeccionado; TC08 abierto; planos de CO05 entregados; conversación final | LYRA_RUTA_LISTA; trazado de descarga preparado |
| Lo que decidió ocultar | Registro GH03; orden MC07; confrontación; prueba del módulo junto a Orun | ORUN_AISLAMIENTO_LISTO; módulo instalado |
| Una voz fuera del cristal | Testimonios CS04, BQ04 y MC07; verdad confirmada en MC03; conversación y grabación con Veya | VEYA_EXPORTACION_LISTA; método y consentimiento registrados |
| Prueba de descarga | Ensayo controlado de CO03 completado después de conocer el protocolo | N0_DESCARGA_PROBADA; conocimiento operativo adquirido |

La prueba local de CO03 puede hacerse antes de terminar la misión de Orun mediante el equipo fijo del laboratorio. El módulo portátil de Orun es necesario para el procedimiento global; por eso ambos requisitos son distintos. Si se vuelve al laboratorio, el ensayo no produce recompensas repetidas.

TRANSFORMACION_DISPONIBLE requiere los cuatro estados de la tabla. Acceder a HZ01 requiere MARA_DERROTADA y AUTORIZACION_CIERRE. Acceder a la elección requiere HORIZONTE_DEFENSAS_DESACTIVADAS. Ver un final registra un indicador en el perfil; no sobrescribe el estado de la campaña anterior al combate.

### Catálogo mínimo antes de producir arte definitivo

Nero: reposo, carrera, salto, caída, aterrizaje, tres ataques, carga y golpe cargado, descendente, esquiva, daño, muerte, pulso, curación y contraataque. H2, H4, H7 y H8 reutilizan poses cuando sea legible, con efectos específicos. Se debe reservar una animación de interacción genérica.

Cada arquetipo enemigo: reposo o patrulla, señal de ataque, ataque, recuperación, daño y muerte. Cada jefe necesita un listado propio por patrón; no se aprueba su producción solo con una ilustración. Los seis jefes son la mayor carga de animación y deben estimarse después de terminar el primero.

Cada región: suelo y paredes, fondo cercano y lejano, objetos funcionales, decoración limitada, variantes de Eco solo para lo interactuable, luces y transiciones. No se dibuja una copia completa del pasado de cada sala cuando solo cambian dos objetos.

Guion mínimo de producción: apertura, conversaciones de los cinco personajes principales, introducciones y salidas de jefes, 12 fragmentos históricos, 8 hallazgos personales, diario de misiones, tres epílogos y todos los mensajes de interfaz. Cada texto tiene identificador, condición de aparición, hablante y versión.

La ficha de producción de cada elemento debe registrar responsable, dependencia, estado, criterio de aceptación y coste real medido. Asignar personas y fechas es una decisión del proyecto que requiere conocer al equipo; los contenidos y dependencias anteriores permiten hacerlo sin volver a definir las reglas fundamentales.
