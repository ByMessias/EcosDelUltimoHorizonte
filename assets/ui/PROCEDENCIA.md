# Audio original del menú

Fecha: 2026-12-02. Creado para Ecos del Último Horizonte con `tools/generate_menu_audio.py`, usando únicamente la biblioteca estándar de Python. No utiliza grabaciones, voces ni música de terceros.

- `horizonte_menu.wav`: ambiente original estéreo de 32 s, 22.050 Hz / PCM16. Capas armónicas, bajo, pulso y campanas sintetizadas, con retardos estéreo circulares. El reproductor del menú habilita el bucle.
- `despertar_intro.wav`: entrada de 2,8 s con ascenso grave, ruido filtrado y señal armónica.
- `menu_focus.wav`: señal breve al cambiar de opción.
- `menu_confirm.wav`: señal de confirmación y de ajuste de volumen.

Regeneración: `python tools/generate_menu_audio.py`. Los WAV finales ya están incluidos; Python no es necesario para ejecutar el juego. La música y los efectos se controlan por buses separados; el menú incluye un volumen general. Este paquete no sustituye los ambientes y la música de campaña pendientes del resto de E11.
