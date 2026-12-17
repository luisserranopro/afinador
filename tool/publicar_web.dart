// Publica la versión web de Diapasón en https://luisserrano.pro/afinador/
//
//   dart run tool/publicar_web.dart            compila, copia, hace commit y push
//   dart run tool/publicar_web.dart --sin-subir  compila y copia, sin commit ni push
//
// Necesita el repositorio de la web (luisserranopro/web) clonado al lado de
// este proyecto, en ../web. Si está en otro sitio, indícalo con la variable
// de entorno WEB_REPO (por ejemplo: set WEB_REPO=D:\repos\web).
//
// Qué hace:
//  1. Comprueba que todo está listo y trae los últimos cambios de la web (git pull).
//  2. Compila: flutter build web --release --base-href /afinador/ --no-web-resources-cdn
//     y la prepara como app instalable (PWA): manifest con el nombre y los
//     colores de la app, y un service worker (sw.js) para que abra sin conexión.
//  3. Sustituye la carpeta afinador/ de la web por la compilación nueva,
//     CONSERVANDO las páginas propias de la web (info, privacidad...: todos los
//     .html de esa carpeta menos index.html).
//  4. Hace commit y push en el repositorio de la web. Cloudflare Pages la
//     publica sola en un par de minutos.

import 'dart:convert';
import 'dart:io';

/// Carpeta (y ruta) dentro de luisserrano.pro.
const carpeta = 'afinador';

/// Opciones extra para `flutter build web`.
const opcionesExtra = <String>[];

/// Archivos del proyecto que tienen que existir antes de compilar.
const necesarios = <String>[];

/// Datos de la app instalable (manifest.json y título de la página).
const nombreApp = 'Diapasón';
const descripcion = 'Afinador para guitarra, ukelele y cualquier instrumento. Sin anuncios y sin conexión.';
const colorFondo = '#111827';
const colorTema = '#111827';

/// Servidores de imágenes que se guardan al verlas, para tenerlas sin conexión.
const servidoresDeImagenes = <String>[];

Future<void> main(List<String> args) async {
  final subir = !args.contains('--sin-subir');
  final proyecto = Directory.current;
  final web = Directory(Platform.environment['WEB_REPO'] ??
      '${proyecto.parent.path}${Platform.pathSeparator}web');

  // 1. Comprobaciones
  if (!File('pubspec.yaml').existsSync()) {
    _fallo('Ejecútalo desde la carpeta del proyecto (la que tiene pubspec.yaml).');
  }
  final indexWeb = File('web${Platform.pathSeparator}index.html');
  if (!indexWeb.existsSync()) {
    _fallo('Falta la carpeta web/ del proyecto. Créala con:\n'
        '  flutter create --platforms web .');
  }
  if (!indexWeb.readAsStringSync().contains(r'$FLUTTER_BASE_HREF')) {
    _fallo(r'web/index.html no tiene <base href="$FLUTTER_BASE_HREF">: sin él la app '
        'no carga desde /$carpeta/. Vuelve a ponerlo en el <head>.');
  }
  for (final f in necesarios) {
    if (!File(f).existsSync()) _fallo('Falta $f (no está en el repositorio a propósito).');
  }
  if (!Directory('${web.path}${Platform.pathSeparator}.git').existsSync()) {
    _fallo('No encuentro el repositorio de la web en ${web.path}.\n'
        'Clónalo al lado de este proyecto:\n'
        '  git clone https://github.com/luisserranopro/web ${web.path}\n'
        'o indica dónde está con la variable WEB_REPO.');
  }
  final version = _version();
  print('==> $carpeta $version → ${web.path}${Platform.pathSeparator}$carpeta');

  if (subir) {
    print('\n==> Trayendo los últimos cambios de la web');
    await _ejecutar('git', ['pull', '--ff-only'], en: web.path);
  }

  // 2. Compilar
  print('\n==> Compilando la versión web');
  await _ejecutar('flutter', [
    'build', 'web', '--release', '--base-href', '/$carpeta/',
    '--no-web-resources-cdn', // CanvasKit dentro de la app: así funciona sin conexión
    ...opcionesExtra,
  ]);
  final build = Directory('build${Platform.pathSeparator}web');
  if (!File('${build.path}${Platform.pathSeparator}index.html').existsSync()) {
    _fallo('La compilación no ha generado build/web/index.html.');
  }
  print('\n==> Poniendo los iconos propios (si hay)');
  _iconos(build);
  print('\n==> Preparando la app instalable (PWA)');
  _prepararPwa(build);

  // 3. Sustituir la carpeta de la web, conservando sus páginas propias
  print('\n==> Copiando a la web');
  final destino = Directory('${web.path}${Platform.pathSeparator}$carpeta');
  destino.createSync(recursive: true);
  for (final e in destino.listSync()) {
    final nombre = e.uri.pathSegments.where((s) => s.isNotEmpty).last;
    final propia = e is File && nombre.endsWith('.html') && nombre != 'index.html';
    if (!propia) e.deleteSync(recursive: true);
  }
  var copiados = 0;
  for (final e in build.listSync(recursive: true)) {
    if (e is! File) continue;
    final relativa = e.path.substring(build.path.length + 1);
    final nombre = relativa.split(RegExp(r'[\\/]')).last;
    // Nunca pisar las páginas propias de la web
    if (!relativa.contains(RegExp(r'[\\/]')) && nombre.endsWith('.html') && nombre != 'index.html') {
      print('   (se conserva la página de la web $nombre)');
      continue;
    }
    final copia = File('${destino.path}${Platform.pathSeparator}$relativa');
    copia.parent.createSync(recursive: true);
    e.copySync(copia.path);
    copiados++;
  }
  print('   $copiados archivos copiados');

  if (!subir) {
    print('\nListo (sin subir). Revisa ${destino.path} y, cuando quieras, haz commit y push en la web.');
    return;
  }

  // 4. Commit y push
  print('\n==> Subiendo a GitHub');
  await _ejecutar('git', ['add', '--all', carpeta], en: web.path);
  final cambios = await Process.run('git', ['diff', '--cached', '--quiet'],
      workingDirectory: web.path, runInShell: true);
  if (cambios.exitCode == 0) {
    print('No hay cambios respecto a la versión publicada.');
    return;
  }
  await _ejecutar('git', ['commit', '-m', '$carpeta web $version'], en: web.path);
  await _ejecutar('git', ['push'], en: web.path);
  print('\nPublicado. En un par de minutos estará en https://luisserrano.pro/$carpeta/');
}

// ---------------------------------------------------------------------------
// Iconos: los de herramientas/iconos sustituyen a los de Flutter por defecto
// ---------------------------------------------------------------------------

void _iconos(Directory build) {
  final origen = Directory('herramientas${Platform.pathSeparator}iconos');
  if (!origen.existsSync()) return;
  for (final f in origen.listSync().whereType<File>()) {
    final nombre = f.uri.pathSegments.last;
    final destino = nombre == 'favicon.png' ? _ruta(build, nombre) : _ruta(build, 'icons${Platform.pathSeparator}$nombre');
    File(destino).parent.createSync(recursive: true);
    f.copySync(destino);
  }
}

// ---------------------------------------------------------------------------
// App instalable (PWA)
// ---------------------------------------------------------------------------

String _ruta(Directory raiz, String nombre) => '${raiz.path}${Platform.pathSeparator}$nombre';

void _prepararPwa(Directory build) {
  // 1. manifest.json con el nombre, la descripción y los colores de la app.
  //    id, start_url y scope propios: cada app se instala por separado aunque
  //    compartan dominio.
  final fManifest = File(_ruta(build, 'manifest.json'));
  final manifest = fManifest.existsSync()
      ? (jsonDecode(fManifest.readAsStringSync()) as Map<String, dynamic>)
      : <String, dynamic>{};
  manifest
    ..['id'] = '/$carpeta/'
    ..['name'] = nombreApp
    ..['short_name'] = nombreApp
    ..['description'] = descripcion
    ..['lang'] = 'es'
    ..['start_url'] = './'
    ..['scope'] = './'
    ..['display'] = 'standalone'
    ..['background_color'] = colorFondo
    ..['theme_color'] = colorTema;
  manifest.putIfAbsent('icons', () => [
        {'src': 'icons/Icon-192.png', 'sizes': '192x192', 'type': 'image/png'},
        {'src': 'icons/Icon-512.png', 'sizes': '512x512', 'type': 'image/png'},
      ]);
  fManifest.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(manifest));

  // 2. Flutter registra su propio service worker (obsoleto: se borra solo al
  //    activarse) en la misma carpeta, y pisaría el nuestro. Se le quita.
  final fBootstrap = File(_ruta(build, 'flutter_bootstrap.js'));
  if (fBootstrap.existsSync()) {
    final js = fBootstrap.readAsStringSync();
    final sinSw = js.replaceAll(RegExp(r'serviceWorkerSettings\s*:\s*\{[^}]*\}\s*,?'), '');
    if (sinSw != js) {
      fBootstrap.writeAsStringSync(sinSw);
      print('   service worker de Flutter desactivado en flutter_bootstrap.js');
    }
  }

  // 3. Service worker propio: guarda la app la primera vez y luego abre sin conexión
  final archivos = <String>[];
  var huella = 0x811c9dc5; // FNV-1a: cambia si cambia cualquier archivo
  final todos = build.listSync(recursive: true).whereType<File>().toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  for (final f in todos) {
    final relativa = f.path.substring(build.path.length + 1).replaceAll(r'\', '/');
    final nombre = relativa.split('/').last;
    final sobra = relativa == 'sw.js' ||
        relativa == 'flutter_service_worker.js' ||
        relativa == 'index.html' || // se guarda como './'
        nombre.startsWith('.') ||
        nombre.endsWith('.map') ||
        nombre.endsWith('.symbols') ||
        // De CanvasKit solo se guardan de antemano las dos variantes que usa
        // el renderizador por defecto; el resto se guarda si llega a pedirse
        (relativa.startsWith('canvaskit/') &&
            !RegExp(r'^canvaskit/(chromium/)?canvaskit\.(js|wasm)$').hasMatch(relativa)) ||
        relativa == 'assets/NOTICES';
    if (sobra) continue;
    archivos.add(relativa);
    for (final b in utf8.encode(relativa)) {
      huella = ((huella ^ b) * 0x01000193) & 0xffffffff;
    }
    for (final b in f.readAsBytesSync()) {
      huella = ((huella ^ b) * 0x01000193) & 0xffffffff;
    }
  }
  final index = File(_ruta(build, 'index.html'));
  for (final b in index.readAsBytesSync()) {
    huella = ((huella ^ b) * 0x01000193) & 0xffffffff;
  }
  final version = huella.toRadixString(16).padLeft(8, '0');
  File(_ruta(build, 'sw.js')).writeAsStringSync(_plantillaSw
      .replaceAll('__APP__', carpeta)
      .replaceAll('__VERSION__', version)
      .replaceAll('__ARCHIVOS__', const JsonEncoder.withIndent('  ').convert(['./', ...archivos]))
      .replaceAll('__IMAGENES__', jsonEncode(servidoresDeImagenes)));

  // 4. index.html: título de la app y registro del service worker
  var html = index.readAsStringSync();
  html = html.replaceFirst(RegExp(r'<title>[^<]*</title>'), '<title>$nombreApp</title>');
  html = html.replaceFirst(
      RegExp(r'<meta name="apple-mobile-web-app-title" content="[^"]*">'),
      '<meta name="apple-mobile-web-app-title" content="$nombreApp">');
  html = html.replaceFirst(RegExp(r'<meta name="description" content="[^"]*">'),
      '<meta name="description" content="$descripcion">');
  // iPhone: sin esta etiqueta, algunas versiones de iOS abren la app con la
  // barra de Safari en vez de a pantalla completa
  if (!html.contains('apple-mobile-web-app-capable')) {
    html = html.replaceFirst('<meta name="apple-mobile-web-app-status-bar-style"',
        '<meta name="apple-mobile-web-app-capable" content="yes">\n  <meta name="apple-mobile-web-app-status-bar-style"');
  }
  if (!html.contains("register('sw.js')")) {
    html = html.replaceFirst('</body>', '''  <script>
    // App instalable: guarda la app para abrirla sin conexión (sw.js lo genera tool/publicar_web.dart)
    if ('serviceWorker' in navigator) {
      window.addEventListener('load', function () {
        navigator.serviceWorker.register('sw.js').catch(function (e) { console.warn('sw.js', e); });
      });
    }
  </script>
</body>''');
  }
  index.writeAsStringSync(html);
  print('   manifest.json, sw.js (${archivos.length + 1} archivos, versión $version) e index.html listos');
}

const _plantillaSw = r"""// Generado por tool/publicar_web.dart — no editar a mano.
// Guarda la app la primera vez que se abre y luego funciona sin conexión.
const VERSION = '__VERSION__';
const CACHE_APP = '__APP__-app-' + VERSION;
const CACHE_EXTERNOS = '__APP__-externos';
const CACHE_IMAGENES = '__APP__-imagenes';
const ARCHIVOS = __ARCHIVOS__;
const IMAGENES = __IMAGENES__;
const MAX_IMAGENES = 400;
const ALCANCE = new URL(self.registration.scope).pathname;

self.addEventListener('install', (e) => {
  e.waitUntil(
    caches.open(CACHE_APP)
      .then((c) => c.addAll(ARCHIVOS.map((a) => new Request(a, { cache: 'reload' }))))
      .then(() => self.skipWaiting())
  );
});

self.addEventListener('activate', (e) => {
  e.waitUntil(
    caches.keys()
      .then((claves) => Promise.all(claves
        .filter((c) => c.startsWith('__APP__-app-') && c !== CACHE_APP)
        .map((c) => caches.delete(c))))
      .then(() => self.clients.claim())
  );
});

async function primeroCache(peticion, nombreCache, maximo) {
  const guardada = await caches.match(peticion);
  if (guardada) return guardada;
  const respuesta = await fetch(peticion);
  if (respuesta && (respuesta.ok || respuesta.type === 'opaque')) {
    const cache = await caches.open(nombreCache);
    await cache.put(peticion, respuesta.clone());
    if (maximo) {
      const claves = await cache.keys();
      for (let i = 0; i < claves.length - maximo; i++) await cache.delete(claves[i]);
    }
  }
  return respuesta;
}

self.addEventListener('fetch', (e) => {
  const peticion = e.request;
  if (peticion.method !== 'GET') return;
  const url = new URL(peticion.url);

  if (peticion.mode === 'navigate') {
    // Solo la app (no las páginas info, privacidad...): red primero, y sin red la copia guardada
    if (url.origin === self.location.origin &&
        (url.pathname === ALCANCE || url.pathname === ALCANCE + 'index.html')) {
      e.respondWith(fetch(peticion).catch(() => caches.match(new URL('./', self.registration.scope).href)));
    }
    return;
  }

  // Archivos de la app
  if (url.origin === self.location.origin && url.pathname.startsWith(ALCANCE)) {
    e.respondWith(primeroCache(peticion, CACHE_APP));
    return;
  }

  // Fuentes y scripts de Google (incluido el SDK de Firebase); nunca las llamadas a sus APIs
  if (url.hostname.endsWith('gstatic.com') || url.hostname === 'fonts.googleapis.com') {
    e.respondWith(primeroCache(peticion, CACHE_EXTERNOS));
    return;
  }

  // Imágenes que se van viendo (carteles...), para verlas luego sin conexión
  if (IMAGENES.includes(url.hostname)) {
    e.respondWith(primeroCache(peticion, CACHE_IMAGENES, MAX_IMAGENES));
    return;
  }
  // Todo lo demás (APIs) va directo a la red
});
""";

String _version() {
  final linea = File('pubspec.yaml')
      .readAsLinesSync()
      .firstWhere((l) => l.startsWith('version:'), orElse: () => 'version: ?');
  return linea.substring('version:'.length).trim();
}

Future<void> _ejecutar(String programa, List<String> args, {String? en}) async {
  final p = await Process.start(programa, args,
      workingDirectory: en, runInShell: true, mode: ProcessStartMode.inheritStdio);
  final codigo = await p.exitCode;
  if (codigo != 0) _fallo('"$programa ${args.join(' ')}" ha terminado con error ($codigo).');
}

Never _fallo(String mensaje) {
  stderr.writeln('\nERROR: $mensaje');
  exit(1);
}
