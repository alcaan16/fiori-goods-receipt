# Decisiones técnicas

Por qué la app es como es, qué alternativas se descartaron y qué limitaciones quedan. Los cambios
de backend para P1 están en [`p1-rap/`](../p1-rap/), con su propio README.

---

## Interfaz

### Fiori Elements en vez de freestyle

Es una app transaccional sobre un business object con borrador. Fiori Elements ya trae lo que eso
pide: editar en borrador, descartar, mensajes del backend en su campo, acciones habilitadas según el
estado y navegación entre niveles. En freestyle habría que escribir todo eso a mano en
controladores.

Freestyle tendría sentido para una pantalla a medida del muelle, por ejemplo la de la báscula con
lectura directa del peso, que no es un patrón de lista y detalle.

### La interfaz sale de las anotaciones del backend

Columnas, filtros, grupos de campos, cabecera, colores y acciones están en las anotaciones del
servicio (metadata extensions en `p1-rap/`, `annotations.cds` en `p1-local/`), no en el front. El
`manifest.json` solo dice qué páginas hay, cómo se navega y dónde va la columna propia.

Así la misma definición vale para la preview del service binding, para esta app y para cualquier
otra app de Fiori Elements sobre el servicio. Es como se trabaja con RAP en S/4HANA y en SAP BTP.

### Flexible column layout y el cuarto nivel

P1 es un árbol de entrada, posición y lote. Con el flexible column layout, la lista y la entrada se
ven a la vez, y luego la entrada y su posición: el modelo se entiende de un vistazo.

El lote es el cuarto nivel contando la lista, y el flexible column layout de Fiori Elements solo
admite rutas de dos o tres columnas. Con cuatro destinos en la ruta, la app fallaba al abrir el
lote. La ruta del lote tiene un único destino y se abre a pantalla completa.

### Carga inicial en la lista

La lista carga datos al abrir, sin pulsar "Ir". En el muelle hay pocas entradas abiertas a la vez y
lo primero que se quiere ver son todas.

### Textos y colores de estado con elementos virtuales

P1 guarda los estados como código (`1`, `2`, `3`). Para enseñarlos como texto y con color, `p1-rap`
usa elementos virtuales calculados por una clase de salida por entidad, que delegan en una clase sin
dependencias con sus tests. Se descartaron una entidad de textos (rompía la preview por la clave),
un `case` en la proyección (una projection view no lo admite) y el cálculo en las vistas R (obliga a
tocar las tablas de draft). La contrapartida: por un elemento virtual no se puede filtrar ni
ordenar, así que el filtro sigue yendo por el código.

---

## Extensión

### La columna Kg/pieza va en el front y la regla en el back

P1 ya valida el peso medio por pieza (`validateWeightPlausibility`), pero las validations saltan al
guardar. La columna avisa mientras se teclea en borrador: con 160 piezas y 1.000 kg sale 6,250 en
rojo, fuera del rango de la panceta (3,5 a 5,5), antes de guardar.

La regla de verdad sigue en el backend, que es el único que bloquea. Si el front y el back no
coincidieran en algún caso, manda el back. La columna lee el rango del material
(`WeightPerUnitMin` y `WeightPerUnitMax`), que la proyección de la posición expone para esto.

### `targetType: 'any'` en el formatter

El formatter recibía los valores ya formateados en español: "702,500" se leía como 702,5 y
"1.000,000" como 1. La columna enseñaba 0,006 donde tenía que salir 6,250. Con
`targetType: 'any'` en cada parte del binding, el formatter recibe el valor de OData sin formatear
(un `Edm.Decimal` llega como texto con punto decimal) y el formato se aplica una sola vez, al final.

---

## Comportamiento

### Side effects

Sin side effects, al cambiar el peso recibido en borrador la desviación no cambiaba en pantalla
hasta guardar, aunque el backend ya la hubiera recalculado. Fiori Elements no puede saber qué campos
dependen de cuáles.

En RAP se declaran en la BDEF de comportamiento y se activan en la de proyección con
`use side effects`. En `p1-local`, con `@Common.SideEffects`. Las cantidades afectan a la propia
posición, y "Aceptar desviación" afecta a la posición y a la entrada.

### Cantidad y unidad en columnas separadas

En Fiori, lo normal es enseñar "160 ST" en una sola celda con
`@Semantics.quantity.unitOfMeasure`. P1 guarda la unidad como texto (`abap.char(3)`) porque un
ABAP environment independiente no tiene configuración de unidades de medida, y con esa anotación la
lectura falla con `No configuration for unit of measure`. La unidad va en su columna, y los grupos
de campos "Albarán" y "Báscula" dejan claro qué cantidad va con qué unidad.

---

## Desarrollo sin sistema SAP

### `p1-local`: una réplica de P1 en CAP

El trial de SAP BTP, donde iba a vivir P1, está fuera de servicio desde finales de noviembre de
2026. El 10 de diciembre SAP anunció que vuelve en 2027 y que no recupera las cuentas existentes. El
ABAP Cloud Developer Trial en Docker, la otra opción gratuita con RAP, se retiró el 17 de noviembre.

La app solo depende del contrato OData del servicio: ruta, entidades, campos, acciones y
anotaciones. Así que se desarrolló contra una réplica de ese contrato en CAP, con borrador,
recálculo de la desviación, totales al guardar y las cuatro acciones. Pasar a P1 es cambiar el
destino del proxy en `ui5.yaml` (`tools/configure-abap.mjs`), pendiente de probar cuando haya
sistema.

La réplica es un doble de pruebas, no P1: no tiene las validations ni el feature control de
"Registrar entrada", que en P1 se deshabilita con desviaciones pendientes y en la réplica responde
con un mensaje de rechazo.

### Dos ajustes de la réplica para que se comporte como RAP

- **La clave de una acción va en el último parámetro.** Fiori Elements llama a las acciones de la
  posición y del lote por la ruta completa (`Receipt(...)/_Item(...)/...`). En CAP, `req.params`
  trae una entrada por cada segmento, y la acción leía la del primero (la entrada): actualizaba
  cero filas sin dar error. Se ve en el recorrido: la desviación aceptada seguía pendiente.
- **La respuesta de la acción lleva `IsActiveEntity`.** En RAP, `result [1] $self` devuelve la
  instancia con la clave completa, y Fiori Elements la refresca en pantalla. La réplica devolvía la
  fila sin `IsActiveEntity`, y el lote bloqueado seguía saliendo como "En inspección" hasta
  recargar.

### Simulador con datos exportados del servicio

Para que la app se pueda ver sin ningún backend, el repositorio trae un simulador (el mockserver de
SAP Fiori tools) con datos exportados del servicio: `npm run start-mock`. Borrador, filtros y
navegación funcionan, pero las acciones no ejecutan ninguna lógica. Los tests OPA5 se limitan por eso
a la navegación.

`tools/refresh-from-backend.mjs` saca de nuevo el `$metadata` y los datos del servicio que tenga la
app detrás, y `tools/split-mock-data.mjs` los separa en un archivo por entidad.

### Tests OPA5 sin reiniciar los datos

Los helpers `iResetMockData` e `iResetTestData` que deja el generador dejaban los tests colgados con
UI5 1.154. Los tests no modifican datos, así que no hace falta reiniciarlos: se quitaron y el
recorrido arranca desde `index.html`.

### Login con `reentranceTicket`

En un SAP BTP ABAP Environment, Fiori tools se conecta con `authenticationType: reentranceTicket`:
el login se hace en el navegador y la app no guarda ninguna credencial. `tools/configure-abap.mjs`
lee de la service key solo la URL del sistema.

---

## Dependencias

### Versiones de npm anteriores al 15 de noviembre de 2026

El 27 de noviembre de 2026 SAP confirmó un incidente de seguridad en GitHub, y varios paquetes
`@sap-ux/*` se publicaron el 26 y el 27. Las dependencias se resolvieron con
`npm install --before=2026-11-15`, quedan fijadas en `package-lock.json` y se instalan con `npm ci`.

### UI5 1.154

La app se generó y se probó con UI5 1.154.0. Desplegada en un ABAP environment, usaría la versión de
UI5 del sistema, no la del `ui5.yaml`.

---

## Fuera de alcance

- **Fiori launchpad.** La integración en el launchpad de un ABAP environment pide licencia de
  cliente o partner.
- **Traducción.** Los textos están en español, como los de P1.
- **Autorizaciones, analítica y app freestyle.**
