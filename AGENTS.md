# Reglas de trabajo para Ecos del Último Horizonte

## Autoridad y alcance

Este archivo se aplica al repositorio donde el equipo coloque el paquete. Atiende primero las instrucciones del usuario. Para el alcance técnico usa docs/ALCANCE_V8.md, PLAN_8_SEMANAS.md, la etapa activa y docs/ESTADO.md. El diseño extenso de docs/referencia es contexto; no incorpora automáticamente sus 72 salas ni sus sistemas pospuestos a la edición de ocho semanas.

Consulta las versiones registradas en tool_versions.json y la documentación correspondiente. Usa GDScript y componentes pequeños. No actualices motor, addons o dependencias durante el ciclo sin una decisión registrada del equipo.

## Trabajo por etapas

Lee el estado antes de editar. Implementa únicamente la etapa o subtarea encargada y sus dependencias aceptadas. Divide una tarea grande en cambios comprobables; ejecuta y corrige por tu cuenta los errores dentro del encargo. No pidas confirmación para cada edición reversible autorizada.

Al terminar, entrega evidencia y deja la etapa pendiente de revisión humana. No marques una aprobación que no haya dado una persona. No avances a la siguiente etapa por el simple hecho de que las pruebas automáticas pasen. El equipo ha elegido revisar, corregir y continuar por etapas.

## Archivos y herramientas

Conserva cambios ajenos y revisa el estado de Git antes de modificar. Trabaja sobre la copia y rama asignadas. Antes de operar por MCP verifica qué ruta de proyecto controla; si no puede determinarse, no realices escrituras por ese puente. Evita modificar externamente una escena con cambios no guardados en el editor.

No presupongas que existe una herramienta MCP: enumera las disponibles y usa su esquema real. Si el puente no funciona, documenta el fallo y utiliza archivos más el ejecutable de Godot cuando esos medios estén disponibles. No atribuyas captura de pantalla o simulación de controles a herramientas que no las ofrecen.

No añadas plugins para funciones simples sin justificar la dependencia. Mantén credenciales, configuraciones locales y tokens fuera del repositorio y de los informes. No publiques, compres, envíes mensajes ni cambies cuentas sin autorización humana específica.

## Verificación

Después de un cambio de código o escena: importar y comprobar errores; ejecutar pruebas relevantes; abrir o ejecutar la escena afectada cuando sea posible. Para guardado, daño y finales añade pruebas de comportamiento, no pruebas que solo repitan constantes.

Los tests usan almacenamiento aislado y jamás borran partidas reales. No declares validación visual, de mando, de rendimiento o de conexión si no se ejecutó. Un test omitido o fallido no cuenta como aprobado. Una importación sin errores no sustituye probar el recorrido.

## Entrega

Indica objetivo resuelto, archivos cambiados, comandos y resultados, instrucciones de prueba manual, errores restantes y versión o commit. Registra el estado y la próxima revisión necesaria. Conserva evidencias útiles en docs/evidencias, sin subir volcados sensibles.

## Convenciones

Identificadores persistentes estables para salas, puertas, objetos y misiones. Datos ajustables en recursos o archivos de datos. Ninguna ruta obligatoria depende de moneda o Resonancia agotable sin recuperación. El mapa y los finales leen el estado de progreso, no lo duplican.

No implementes doble salto, reflejo, rebobinado universal, nuevos enemigos o nuevas regiones porque aparezcan en la referencia extensa. No uses arte generado como sprite final sin comprobar cuadrícula, transparencia, alineación y lectura a escala real.
