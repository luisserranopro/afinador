# Ficha de Google Play: Diapasón

Todo lo que pide Play Console, en el orden en que lo pide. Los límites de
caracteres están comprobados.

## Ficha principal (Crecer → Presencia en Play Store → Fichas de la tienda)

### Español (es-ES), idioma predeterminado

**Nombre de la app** (máx. 30): 

```
Diapasón: afinador de guitarra
```

**Descripción breve** (máx. 80):

```
Afina guitarra, ukelele o cualquier instrumento. Sin anuncios y sin conexión.
```

**Descripción completa** (máx. 4000):

```
Diapasón es un afinador sencillo y preciso para guitarra, ukelele y cualquier instrumento. Toca una cuerda y la aguja te dice al momento si está grave, aguda o afinada.

GUITARRA
Afinación estándar y las alternativas más usadas: Drop D, medio tono abajo, un tono abajo, DADGAD y Open G.

UKELELE
Estándar con Sol agudo, Sol grave y barítono.

CROMÁTICO
Reconoce cualquier nota, de unos 60 a 1500 Hz. Sirve para bajo, violín, mandolina, bandurria, voz o lo que quieras afinar.

CÓMO FUNCIONA
• Detecta sola qué cuerda estás tocando.
• Si una cuerda está muy desafinada, toca su botón para fijarla y la compara siempre con esa.
• Cada cuerda se marca con ✓ cuando se mantiene afinada.
• Precisión de un par de cents, gracias al algoritmo YIN.

AJUSTES
• La de referencia de 430 a 450 Hz (440 Hz por defecto).
• Nombres de notas en Do-Re-Mi o en C-D-E.
• Recuerda tu instrumento y tus ajustes.

RESPETA TU PRIVACIDAD
• Sin anuncios.
• Sin registro ni cuentas.
• Funciona sin conexión.
• El micrófono solo se usa mientras la app está abierta. El sonido se analiza en el propio móvil: no se graba, no se guarda y no se envía a ningún sitio.

Diapasón está hecho por Luis Serrano Donaire, profesor de Desarrollo de Aplicaciones Multiplataforma. Si echas en falta una afinación o algo no funciona como esperas, escríbeme a info@luisserrano.pro.
```

### Inglés (en-US), traducción

**App name** (max. 30):

```
Diapasón: Guitar Tuner
```

**Short description** (max. 80):

```
Tune your guitar, ukulele or any instrument. No ads, works offline.
```

**Full description** (max. 4000):

```
Diapasón is a simple, accurate tuner for guitar, ukulele and any other instrument. Play a string and the needle shows instantly whether it is flat, sharp or in tune.

GUITAR
Standard tuning plus the most popular alternatives: Drop D, half step down, whole step down, DADGAD and Open G.

UKULELE
Standard (high G), low G and baritone.

CHROMATIC
Detects any note from about 60 to 1500 Hz. Use it for bass, violin, mandolin, voice or anything else you want to tune.

HOW IT WORKS
• Detects automatically which string you are playing.
• If a string is way out of tune, tap its button to lock it and always compare against that string.
• Each string gets a ✓ once it stays in tune.
• Accurate to a couple of cents, thanks to the YIN algorithm.

SETTINGS
• Reference pitch from 430 to 450 Hz (440 Hz by default).
• Note names as C-D-E or Do-Re-Mi.
• Remembers your instrument and settings.

YOUR PRIVACY
• No ads.
• No sign-up, no accounts.
• Works offline.
• The microphone is only used while the app is open. Sound is analysed on your phone: it is never recorded, stored or sent anywhere.

Made by Luis Serrano Donaire. Missing a tuning or something not working? Write to info@luisserrano.pro.
```

## Gráficos

| Qué | Archivo | Estado |
|---|---|---|
| Icono 512 × 512 | `store/icono-512.png` | Listo |
| Gráfico destacado 1024 × 500 | `store/imagen-destacada-1024x500.png` | Listo |
| Capturas de teléfono (mín. 2, recomendado 4–8) | — | Hazlas en tu móvil |

Capturas que recomiendo, en este orden:

1. Guitarra estándar con una cuerda **afinada** (aguja verde en el centro).
2. Guitarra con una cuerda **desafinada** (aguja a un lado).
3. **Ukelele.**
4. **Cromático** con una nota cualquiera.
5. **Ajustes** (La de referencia y notación).

En Android: botón de encendido + bajar volumen. Si quieres, pásamelas y les
pongo marco y un titular encima.

## Datos de contacto (Presencia en Play Store → Configuración de la tienda)

- **Categoría:** Aplicación → **Música y audio**
- **Etiquetas:** Afinador, Música, Instrumentos musicales
- **Correo:** info@luisserrano.pro
- **Sitio web:** https://luisserrano.pro/afinador/info

## Contenido de la app (Supervisar y mejorar → Política → Contenido de la app)

**Política de privacidad:**
`https://luisserrano.pro/afinador/privacidad`

**Acceso a la app:** Todas las funciones están disponibles sin restricciones
de acceso.

**Anuncios:** No, la app no contiene anuncios.

**Clasificación del contenido:**
- Categoría: **Todas las demás categorías de aplicaciones**
  (utilidad/herramienta, no es un juego).
- Respuesta **No** a todo: violencia, sexo, lenguaje, drogas, apuestas,
  interacción entre usuarios, compartir ubicación, compras digitales.
- Resultado esperado: PEGI 3 / Para todos.

**Público objetivo:** **13 años o más** (13-15, 16-17 y 18+).
Si marcas menores de 13, Google aplica la política de Familias y pide más
revisiones. La app es apta para todos, pero no está dirigida a niños.

**Seguridad de los datos:**
- ¿Recoge o comparte la app alguno de los tipos de datos de usuario
  necesarios? → **No.**

  Es correcto aunque use el micrófono. Para Google, «recoger» significa
  enviar datos fuera del dispositivo, y el audio se analiza al momento en el
  móvil sin guardarse ni enviarse. Por eso no hay que marcar «Audio».
- Con eso el formulario termina: aparecerá **«No se recogen datos»** y **«No
  se comparten datos con terceros»**.

**Aplicación gubernamental / financiera / de salud:** No.

**Permisos:** solo `RECORD_AUDIO`, explicado en la política de privacidad.

## Antes de subir el .aab

- [ ] `version: 1.0.0+1` en `pubspec.yaml` (súbela en cada versión nueva).
- [ ] `android:label="Diapasón"` y el permiso `RECORD_AUDIO` en el
      `AndroidManifest.xml`.
- [ ] Clave de subida `afinador-upload.jks` y `android/key.properties`
      (fuera de Git).
- [ ] `flutter build appbundle --release`
- [ ] Prueba interna primero. Si Play Console te pide la **prueba cerrada
      con 12 personas durante 14 días** (cuentas personales creadas desde
      finales de 2023), es el mismo trámite que hiciste con Saldado.
