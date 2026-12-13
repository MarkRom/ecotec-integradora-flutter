# Clientes y entregas

App Android en Flutter para pequeños negocios que venden por WhatsApp o Instagram y entregan a domicilio. Guarda a cada cliente con su dirección y su ubicación oficial (provincia, cantón y parroquia), los agrupa por zona para armar las entregas del día y comparte la dirección completa con el motorizado.

## Pruébela en línea, sin instalar nada

**Teléfono Android en línea: <https://android.custronix.com>**

Armé un emulador Android en una máquina virtual de mi computador, con la última versión de la app instalada. Se abre en el navegador y se maneja con el mouse y el teclado.

Profesor, puede entrar con su correo de ECOTEC (`gr*****@ecotec.edu.ec`): escribe el correo y le llega un código de un solo uso. Mis compañeros de equipo entran con el correo que me dieron; la lista está en [El emulador](#el-emulador). Los pasos están en [Cómo probar la app](#cómo-probar-la-app-para-el-docente).

Si prefiere instalarla en un teléfono, el APK está en [Releases](https://github.com/MarkRom/ecotec-integradora-flutter/releases/latest).

## Una API propia

**Código y documentación de la API: <https://forge.custronix.com/ecotec/api-territorial>**

Los países, provincias, cantones y parroquias que usa la app salen de una API REST que armé para este proyecto. La hice porque REST Countries ya no funciona en su versión libre y ninguna API gratuita trae las parroquias de Ecuador.

Tiene Ecuador completo con el clasificador oficial del INEC 2026, Estados Unidos con datos del Census Bureau y el resto del mundo con Countries States Cities Database. Se puede probar en el navegador, por ejemplo con las provincias de Ecuador: <https://prog-movil.custronix.com/api/territorial/v1/paises/EC/divisiones>

Las consultas y cómo está hecha están en [La API](#la-api).

## El problema

Un emprendimiento pequeño anota las direcciones en el chat o en un cuaderno. Cada pedido vuelve a preguntar "¿a dónde le envío?", la dirección llega mal escrita ("Quito", "UIO", "Inaquito") y armar la ruta del día por sectores se vuelve un enredo.

En la app la ubicación no se escribe, se elige en listas: Ecuador › Pichincha › Quito › Iñaquito. Así queda bien escrita y con su código oficial del INEC. Con eso la app puede agrupar a los clientes por zona y contar cuántas entregas hay en cada una.

## Autor

| Campo | Dato |
| --- | --- |
| Nombre | Marco Romero |
| Usuario de GitHub | MarkRom |
| Asignatura | Programación para Dispositivos Móviles (Programación IV), Universidad Ecotec |
| Docente | Gregorio Cruz |
| Colaboradores | Karen Constante ([Karensoporte](https://github.com/Karensoporte)) y Johana Barragán ([jbarragan1981](https://github.com/jbarragan1981)) |

## Capturas

| Nuevo cliente | Entregas por zona | Explorar |
| --- | --- | --- |
| ![Nuevo cliente con la ubicación en cascada](docs/capturas/01-nuevo-cliente.gif) | ![Lista por zona, marcar entregado y compartir](docs/capturas/02-entregas-por-zona.gif) | ![Recorrido por Ecuador y búsqueda](docs/capturas/03-explorar.gif) |

## Funcionalidades

Pestaña "Clientes":

- Lista de clientes agrupada por zona (parroquia y cantón), con cuántos hay en cada una y un resumen: "Por entregar: 5 en 3 zonas".
- Filtro por estado: por entregar, entregados o todos.
- Formulario para crear y editar un cliente, con validaciones: nombre de 3 a 60 caracteres, celular de Ecuador (10 dígitos que empiezan con 09; acepta espacios y guiones al escribir), calle de 5 a 120 caracteres, referencia opcional de hasta 200 y ubicación obligatoria hasta el último nivel.
- Ubicación en cascada desde la API: país › provincia › cantón › parroquia, y parroquia urbana cuando la hay. Cada lista se llena con lo elegido en la anterior.
- Detalle del cliente: marcar entregado o por entregar, compartir la dirección (WhatsApp o lo que tenga el teléfono), copiarla, editar y eliminar con confirmación.

Pestaña "Explorar":

- Lista de países con filtro y botón "Cargar más" (la API entrega hasta 100 por página).
- Detalle del país: bandera, capital, región, población, moneda, prefijo telefónico, dominio y zonas horarias.
- Divisiones del país y de cada división, con la ruta en migas (País › Provincia › Cantón).
- Búsqueda con formulario validado: texto de 2 a 60 caracteres y filtro opcional por país.
- Favoritos con nota, guardados en SQLite.

En toda la app:

- Caché de las respuestas de la API con ETag. Sin red, la app usa la copia guardada y lo avisa. Los clientes viven en el teléfono, así que funcionan sin conexión.
- Estados de carga y de error con botón "Reintentar".
- Pantalla "Acerca de" con las fuentes de datos, sus licencias y el tamaño de la caché.

## Tecnologías y paquetes

- Flutter 3.50.1 y Dart 3.14, solo Android. Material 3 viene del paquete `material_ui`, que es donde Flutter 3.50 lo publica.
- [`http`](https://pub.dev/packages/http): consultas a la API.
- [`sqflite`](https://pub.dev/packages/sqflite): base de datos local (clientes, favoritos y caché).
- [`path`](https://pub.dev/packages/path): ruta del archivo de la base.
- [`share_plus`](https://pub.dev/packages/share_plus): compartir la dirección.
- [`sqflite_common_ffi`](https://pub.dev/packages/sqflite_common_ffi) (solo desarrollo): base en memoria para las pruebas.

La navegación usa `Navigator` y los datos pasan por el constructor. El estado se maneja con `setState` y `FutureBuilder`.

El código está dividido en widgets. Las pantallas solo cargan los datos, guardan el estado y arman la vista con widgets de `lib/widgets/`; ninguna pasa de 135 líneas.

```
lib/
  main.dart        abre la base, crea los servicios y arranca la app
  models/          Cliente, Ubicacion, Pais, Division, Pagina, Favorito, Fuente, ResultadoBusqueda
  services/        ApiTerritorial, CacheLocal, BaseDatos, ClientesRepositorio, FavoritosRepositorio
  screens/         principal (pestañas), clientes, cliente, formulario, inicio, país, división,
                   búsqueda, favoritos, acerca
  widgets/         selector de ubicación, tarjetas, encabezados de zona, vistas de carga y error...
  utils/           formato, validadores y mensajes de error
```

## Instrucciones

Necesitas Flutter 3.50.1 y el SDK de Android.

```bash
git clone https://github.com/MarkRom/ecotec-integradora-flutter.git
cd ecotec-integradora-flutter
flutter pub get
flutter run                      # con un teléfono o emulador Android
flutter analyze
flutter test
flutter build apk --release      # el APK queda en build/app/outputs/flutter-apk/
```

El permiso `INTERNET` ya está en `AndroidManifest.xml`; sin él, el APK de release no llega a la API.

La CI de GitHub Actions (`.github/workflows/ci.yml`) revisa el formato, analiza y prueba en cada push a `main` y en cada pull request. Compila el APK en `main` y, con una etiqueta `v*`, lo publica en un Release.

## La API

La app consume una API REST que armé para este proyecto: `https://prog-movil.custronix.com/api/territorial/v1`.

La armé porque REST Countries, la API sugerida para el tema, ya no funciona en su versión libre, y ninguna API gratuita trae las parroquias de Ecuador. Para la app es una API más: responde JSON por HTTPS y se consume con `http`, `async`/`await` y modelos con `fromJson`.

Qué tiene:

- Los 250 países del mundo, con capital, moneda, población, bandera y zonas horarias.
- Ecuador completo con el clasificador oficial del INEC 2026: 24 provincias, 223 cantones, 1048 parroquias y 269 parroquias urbanas.
- Estados Unidos con datos del Census Bureau 2025: 51 estados, 3144 condados y 19 481 ciudades. Cada ciudad está en su condado; eso lo calculé con los límites oficiales de cada condado.
- El resto del mundo con estados y ciudades de Countries States Cities Database.

| Consulta | Para qué |
| --- | --- |
| `GET /v1/paises?q=&pagina=&limite=` | Lista de países |
| `GET /v1/paises/{iso2}` | Un país con todos sus datos |
| `GET /v1/paises/{iso2}/divisiones` | Primer nivel del país (en Ecuador, las provincias) |
| `GET /v1/divisiones/{id}` | Una división con su ruta |
| `GET /v1/divisiones/{id}/hijos` | El nivel siguiente (cantones, parroquias...) |
| `GET /v1/buscar?q=&pais=` | Búsqueda en países y divisiones |
| `GET /v1/salud` | Estado de la API y versión de los datos |

Se puede probar en el navegador, por ejemplo con las provincias de Ecuador: <https://prog-movil.custronix.com/api/territorial/v1/paises/EC/divisiones>

Cómo está hecha: un servicio en Dart (paquete `shelf`) que lee una base SQLite de solo lectura. La base se arma una sola vez con un script de Python que descarga las fuentes oficiales y comprueba su huella SHA-256. El servicio corre en un contenedor en mi servidor, detrás de nginx con HTTPS. Responde con `ETag` y `Cache-Control`, que es lo que la app usa para su caché.

Código y documentación de la API: <https://forge.custronix.com/ecotec/api-territorial>

## El emulador

Para que se pueda probar la app sin instalar nada, tengo un teléfono Android de prueba en línea: <https://android.custronix.com>

Es el emulador oficial de Android corriendo en una máquina virtual de mi computador, con la última versión de la app instalada. Su pantalla se transmite al navegador con [ws-scrcpy](https://github.com/NetrisTV/ws-scrcpy), un proyecto de software libre, y se maneja con el mouse y el teclado. La entrada está protegida: solo pasan los correos que yo autorizo, y a cada uno le llega un código de un solo uso.

Correos autorizados (aquí van tapados porque el repositorio es público):

- Docente: su correo de ECOTEC (`gr*****@ecotec.edu.ec`).
- Johana Barragán: su correo personal (`jo*****@hotmail.com`).
- Karen Constante: su correo personal (`ka*****@gmail.com`).

Si alguien del equipo necesita entrar con otro correo, me lo pasa y lo agrego.

### Cómo probar la app (para el docente)

1. Entrar a <https://android.custronix.com> e ingresar con su correo de ECOTEC (`gr*****@ecotec.edu.ec`). Llega un código de un solo uso.
2. Pulsar "Abrir el teléfono". La pantalla del teléfono aparece en el navegador.
3. Tocar con el clic del mouse. Para escribir con el teclado del computador, activar el botón del teclado en la barra lateral (el panel "? Ayuda" explica cada botón).
4. Abrir la app "Clientes y entregas" si no está abierta.

Qué probar:

- "Nuevo cliente": guardar vacío para ver las validaciones, y luego elegir la ubicación hasta la parroquia.
- En el detalle del cliente: "Marcar entregado", "Compartir dirección" y "Copiar".
- Pestaña "Explorar": Ecuador › una provincia › un cantón, la búsqueda y la pantalla "Acerca de".

Si el teléfono no responde, por favor avisarme y lo reinicio.

## Investigación

### Tema

Base de datos local con sqflite: el CRUD de clientes, la migración de la base entre versiones y una caché de datos jerárquicos con ETag.

### Qué problema resuelve

Los clientes tienen que quedarse en el teléfono aunque no haya red: el negocio los consulta en la calle. Por eso viven en SQLite y no en un servidor.

La ubicación sale de la API, y el árbol territorial es grande: 250 países, más de 1 000 parroquias solo en Ecuador y más de 19 000 ciudades en Estados Unidos. Pedir las mismas listas cada vez que se abre el formulario gasta datos y deja la app inútil sin red. Guardo cada respuesta en SQLite con la URL como clave. Para saber si una copia vieja sigue valiendo uso el ETag que manda la API: se lo devuelvo en `If-None-Match` y, si los datos no cambiaron, el servidor contesta 304 sin cuerpo.

### Cómo se instala y se configura

```bash
flutter pub add sqflite path http
flutter pub add dev:sqflite_common_ffi
```

`BaseDatos.abrir` crea `explorador.db`, hoy en la versión 2, con tres tablas:

```sql
CREATE TABLE cache_respuestas (url TEXT PRIMARY KEY, cuerpo TEXT, etag TEXT, guardado INTEGER);
CREATE TABLE favoritos (id TEXT PRIMARY KEY, tipo TEXT, nombre TEXT, detalle TEXT, nota TEXT, creado INTEGER);
CREATE TABLE clientes (id INTEGER PRIMARY KEY AUTOINCREMENT, nombre TEXT NOT NULL,
  telefono TEXT NOT NULL, calle TEXT NOT NULL, referencia TEXT, division_id TEXT NOT NULL,
  codigo TEXT, ruta TEXT NOT NULL, estado TEXT NOT NULL, creado INTEGER NOT NULL,
  actualizado INTEGER NOT NULL);
```

La versión 1 no tenía `clientes`. Quien ya tenía la app instalada no pasa por `onCreate`, así que la tabla se crea en `onUpgrade` cuando la versión anterior es menor que 2. No se borra nada: los favoritos y la caché siguen.

`abrir` recibe una fábrica y una ruta opcionales. En las pruebas le paso `databaseFactoryFfi` y `inMemoryDatabasePath` para trabajar con una base en memoria, sin teléfono.

### Código clave: la caché con ETag

Es el centro de `ApiTerritorial._consultar` (`lib/services/api_territorial.dart`), sin el manejo de errores:

```dart
final copia = await _cache.leer(url.toString());

// 1. Copia de menos de 24 horas: no toco la red.
if (copia != null &&
    ahora.difference(copia.guardado) < ApiConfig.vigenciaCache) {
  return Respuesta(_leerCuerpo(copia.cuerpo, desdeJson));
}

// 2. Copia vieja: pregunto al servidor si sigue valiendo.
respuesta = await _cliente.get(url, headers: {
  if (copia?.etag != null) 'If-None-Match': copia!.etag!,
});

if (respuesta.statusCode == 304 && copia != null) {
  // 3. 304: los datos no cambiaron. Solo renuevo la fecha.
  await _cache.marcarRenovada(copia.url, ahora);
  return Respuesta(_leerCuerpo(copia.cuerpo, desdeJson));
}

// 4. 200: guardo el cuerpo nuevo y su ETag.
await _cache.guardar(
  url: url.toString(),
  cuerpo: cuerpo,
  guardado: ahora,
  etag: respuesta.headers['etag'],
);
```

Lo que hace cada paso:

1. `leer` busca por URL en `cache_respuestas`. La URL incluye los parámetros (`?q=...&pagina=2`), así cada página y cada filtro tiene su propia copia.
2. Si la copia tiene menos de 24 horas, no hay petición. La API manda `Cache-Control: max-age=86400`, y uso el mismo plazo.
3. Con una copia más vieja envío el ETag en `If-None-Match`. Un 304 no trae cuerpo: me quedo con el que tengo y `marcarRenovada` mueve la fecha para que cuente otras 24 horas.
4. Un 200 trae datos nuevos. `guardar` usa `ConflictAlgorithm.replace`, que reemplaza la fila de esa URL.

Si la petición falla por falta de red y hay una copia, uso la copia aunque sea vieja y devuelvo `sinRed: true`; las pantallas muestran el aviso "Sin conexión". Si no hay copia, lanzo una `ApiException` con un mensaje claro.

### Dificultades encontradas

- **Tildes rotas.** Si la respuesta no declara `charset`, `package:http` decodifica el cuerpo como latin1. Ahora decodifico `bodyBytes` como UTF-8 yo mismo. Lo encontré con una prueba que fallaba.
- **ETag débil.** La API responde `W/"..."`. Lo reenvío tal cual en `If-None-Match`; para un GET la comparación débil es válida (RFC 9110).
- **La tabla nueva en un teléfono que ya tenía la app.** Al agregar `clientes`, el emulador seguía con la base de la versión 1 y `onCreate` no se volvía a ejecutar. Lo resolví subiendo la versión y creando la tabla en `onUpgrade`. Hay una prueba que abre una base de la versión 1 y comprueba que sube a la 2.
- **Zonas con el mismo nombre.** "Bolívar, Bolívar" existe en dos provincias. Agrupo a los clientes por el id de la división y no por el nombre.
- **`/buscar` no pagina.** Siempre devuelve la página 1. La pantalla de búsqueda avisa cuando hay más resultados que los mostrados y pide afinar la búsqueda.

### Fuentes consultadas

1. Paquete sqflite: <https://pub.dev/packages/sqflite>
2. Flutter, "Persist data with SQLite": <https://docs.flutter.dev/cookbook/persistence/sqlite>
3. sqflite, ejemplo de migración con `onUpgrade`: <https://github.com/tekartik/sqflite/blob/master/sqflite/doc/migration_example.md>
4. Paquete sqflite_common_ffi (base en memoria para pruebas): <https://pub.dev/packages/sqflite_common_ffi>
5. MDN, cabecera `ETag`: <https://developer.mozilla.org/es/docs/Web/HTTP/Reference/Headers/ETag>
6. MDN, cabecera `If-None-Match` (solo en inglés): <https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/If-None-Match>
7. RFC 9110, sección 15.4.5 (304 Not Modified): <https://www.rfc-editor.org/rfc/rfc9110.html#section-15.4.5>

## Colaboración

Pull Requests recibidos y sus autores:

- [#8 Compartir la hoja de ruta de entregas por zona](https://github.com/MarkRom/ecotec-integradora-flutter/pull/8), de Johana Barragán ([jbarragan1981](https://github.com/jbarragan1981)), con el issue #9. Lo uní el 12 de diciembre de 2026.
- [#7 Mejorar el seguimiento y la actualización de clientes](https://github.com/MarkRom/ecotec-integradora-flutter/pull/7), de Karen Constante ([Karensoporte](https://github.com/Karensoporte)), con el issue #6. Lo uní el 13 de diciembre de 2026, después de resolver en su rama el conflicto con el #8.

Pull Requests que envié: [#14 en app_clima](https://github.com/jbarragan1981/app_clima/pull/14) (Johana Barragán) y [#5 en repositoriokarencons_ecotec](https://github.com/Karensoporte/repositoriokarencons_ecotec/pull/5) (Karen Constante).

## Uso de IA

| Campo | Respuesta del estudiante |
|---|---|
| Nombre del estudiante | Marco Giovanny Romero Villagómez |
| ¿Usó IA en esta actividad? | Sí |
| Herramienta(s) y versión | Claude (Anthropic) con el modelo Claude Sonet y Claude Haiku. OpenCode con Qwen 3.6 27B |
| Partes del trabajo en que la usó | Planificación de la App, Código Base, pruebas automáticas de la aplicación para detectar errores. Investigación. |
| Para qué la usó | Para proponer ideas de enfoque, generar el código a partir de mis indicaciones, explicar errores para entender que necesito cambiar. |
| 2 o 3 instrucciones (prompts) principales que escribió | “Necesito planificar la estructura de una aplicación en Flutter, he investigado los ejemplos de API que se pueden usar de api y quiero la estructura y los pasos a realizar para montar usando la infraestructura que he creado en el vps Oracle, Vamos a usar mi equipo cnx-work para las pruebas con la vm montada que ya existe” “El api no está trayendo las parroquias de forma adecuada, el código que escribí presenta un error en la consulta, envio el log de error al parecer cometí un error en las llamadas revisalo e indicame cual es el error y que debo corregir y como lo evito en  las demás llamadas” |
| Qué modificó, corrigió o descartó de lo que generó la IA | Descarté las primeras ideas porque eran muy simples en su enfoque y elegí la libreta de clientes y entregas. En la investigación descarte el uso de una API de pago porque no era pública y no demostrable para mis compañero y docente. Descarté código de api que intentaba hacer un api muy extenso y me enfoqué en hacer una más simple con niveles de detalles para Ecuador únicamente. |
| Archivos o commits donde hay código asistido por IA | Código de lib/ y test/ en MarkRom/ecotec-integradora-flutter. |

Declaro que la información anterior es verdadera, que entiendo y puedo explicar todo el código y contenido que entrego, y que el trabajo refleja mi propio aprendizaje. Acepto que el docente verifique mi autoría.

Fecha: 11/12/2026

## Enlaces

- Emulador para probar la app: <https://android.custronix.com>
- APK: <https://github.com/MarkRom/ecotec-integradora-flutter/releases/latest>
- API: <https://prog-movil.custronix.com/api/territorial/v1/salud>
- Código de la API: <https://forge.custronix.com/ecotec/api-territorial>

## Fuentes de datos y atribución

La API junta tres fuentes. La app las muestra en "Acerca de".

- **INEC**, Clasificador Geográfico Estadístico 2026 (v2, actualizado al 31-dic-2025). Licencia CC BY 4.0. <https://www.ecuadorencifras.gob.ec/>
- **Countries States Cities Database**, v6.4.0-export.1. Licencia ODbL 1.0. <https://github.com/dr5hn/countries-states-cities-database>
- **U.S. Census Bureau**, Gazetteer Files y Cartographic Boundary Files 2025. Son datos del gobierno federal de EE. UU. y se cita la fuente. <https://www.census.gov/geographies/reference-files/time-series/geo/gazetteer-files.html>
