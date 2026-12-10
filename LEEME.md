# VistaPájaro para iPhone (prototipo)

Con la app abierta, el iPhone lee la cámara del jardín por RTSP y cada segundo saca un fotograma.
Si detecta movimiento, Apple Vision confirma que es un pájaro y lo recorta. Después el modelo
Core ML identifica la especie en el propio móvil y la app te avisa con la foto. Todo es local y gratis.

## Estructura
- `VistaPajaro/Diseno/Estilo.swift`: tokens Liquid Glass (#07090B, borde especular, radios y resortes).
- `VistaPajaro/Componentes/`: TarjetaCamara, PildoraEstado, BotonVigilar, FilaAvistamiento y CamaraView (VLC).
- `VistaPajaro/Pantallas/`: pantalla principal y ajustes de la cámara.
- `VistaPajaro/Datos/BirdSpecies.swift`: modelo `Avistamiento` y datos de ejemplo, separados de las vistas.
- `VistaPajaro/Motor/`: Vigilante (bucle), DetectorMovimiento, Identificador (Vision + Core ML) y Avisos.
- `VistaPajaro/Modelos/`: `Aves.mlpackage` (se genera) y `nombres_es.json` (nombres en español).
- `herramientas/convertir_modelo.py`: genera el modelo de especies. Funciona en Windows.
- `design-reference/avifauna-apple-mockup.html`: referencia visual.

## Pasos (gratis, desde Windows)
1. **Compilar en la nube**: GitHub compila la app en un Mac gratis cada vez que se sube código
   (`.github/workflows/compilar-ipa.yml`), y también genera el modelo de especies. Al terminar, en
   la pestaña *Actions* del repositorio, descarga `VistaPajaro-ipa` y descomprímelo para tener `VistaPajaro.ipa`.
2. **Preparar Windows**: instala **iTunes** e **iCloud** desde la web de Apple (no la versión de Microsoft Store)
   y **Sideloadly** desde sideloadly.io.
3. **Instalar**: conecta el iPhone por cable, abre Sideloadly, arrastra `VistaPajaro.ipa`, pon tu Apple ID y pulsa *Start*.
4. **En el iPhone**: Ajustes › General › VPN y gestión de dispositivos › confía en tu Apple ID. Después,
   Ajustes › Privacidad y seguridad › **Modo de desarrollador** › activar (se reinicia el móvil).
5. **Cada 7 días** la firma gratuita caduca: vuelve a pulsar *Start* en Sideloadly (con el cable o por wifi).

## Límites
- Solo vigila con la app abierta y en pantalla. La app evita que la pantalla se bloquee mientras vigila; mejor tener el móvil enchufado.
- El iPhone tiene que estar en la misma wifi que la cámara.
- El modelo por defecto conoce 525 especies (de todo el mundo), y algunas aves de jardín españolas pueden faltar.
- Aún no está probado en un iPhone real: es el primer borrador del código.
