#### Parte de un portfolio de cuatro proyectos sobre el mismo hilo funcional: recepción → lote → FEFO → alerta de caducidad, con su interfaz Fiori. Ver el conjunto en [alcaan16.es](https://alcaan16.es/)
---

# Entradas de mercancía · App SAP Fiori Elements

App **SAP Fiori Elements** (List Report y Object Page sobre **OData V4**) para el servicio de
[zgr-goods-receipt](https://github.com/alcaan16/zgr-goods-receipt), la entrada de mercancía con lote
y doble unidad de medida de una planta cárnica: lista de entradas, detalle de cada entrada con sus
posiciones y detalle de cada lote.

`SAP Fiori Elements` · `OData V4` · `Flexible column layout` · `Side effects` · `Modelo de programación flexible` · `OPA5` · `CAP`

![Recorrido por la app](docs/img/recorrido.gif)

> **Estado.** La app se ejecuta contra `p1-local`, una réplica en CAP del servicio de P1 con la
> misma ruta OData, las mismas entidades, campos y acciones, y anotaciones equivalentes. Los cambios
> que P1 necesita para la interfaz están en [`p1-rap/`](p1-rap/), escritos y sin activar: desde
> noviembre de 2026 no hay ningún sistema SAP gratuito donde hacerlo (apartado 7).

---

## 1. Qué problema resuelve

En el muelle de recepción hay tres preguntas que se repiten cada mañana: qué entradas tienen una
desviación pendiente, si esa desviación se acepta (y con qué motivo) y qué lotes caducan antes.

El servicio de P1 ya tiene las reglas: desviación entre albarán y báscula, aceptación con motivo,
validación del peso medio por pieza y vida útil mínima. Lo que le faltaba era una pantalla que
respondiera a esas tres preguntas sin leer códigos: su única interfaz es la preview del service
binding, con los estados como `1`, `2` y `3`.

---

## 2. Arquitectura

```
contrato OData V4 de P1 (ZUI_GR_RECEIPT_O4)
  │
  ├── p1-local/   réplica en CAP: la que se ejecuta hoy
  │                 mismas entidades, acciones y anotaciones; borrador y side effects
  │
  ├── p1-rap/     cambios para P1 en RAP: sin activar
  │                 elementos virtuales (texto y color), etiquetas y side effects en la BDEF
  │
  └── receiptmanage/   la app: Fiori Elements, flexible column layout
                        manifest.json, columna propia Kg/pieza, simulador y tests OPA5
```

La interfaz sale de las anotaciones del backend, que es como se trabaja con RAP en S/4HANA y en
SAP BTP. En el front solo hay configuración (`manifest.json`) y una extensión: la columna Kg/pieza.

La app solo depende del contrato OData: ruta, entidades, campos, acciones y anotaciones. Por eso se
ha podido desarrollar contra la réplica, y pasar a P1 es cambiar el destino del proxy en `ui5.yaml`
(`tools/configure-abap.mjs`). Ese paso está pendiente de probar con P1.

---

## 3. Qué enseña

**Lista de entradas.** Proveedor con nombre, albarán, fecha, estado con texto y color, total de
unidades y de kilos.

![Lista de entradas](docs/img/01-lista.png)

**Entrada.** Cabecera con el estado, total de unidades, peso total y peso medio por pieza. Las
posiciones se abren en una segunda columna sin perder la lista.

![Entrada con desviación](docs/img/02-entrada.png)

**Posición.** Dos grupos de campos, "Albarán" y "Báscula", con unidades y kilos esperados y
recibidos: la doble unidad de Catch Weight a la vista. La desviación en porcentaje lleva el color de
su estado. "Aceptar desviación" abre un diálogo con el motivo en desplegable y una observación; al
aceptarla, la posición y la entrada se refrescan sin recargar y la entrada ya se puede registrar.

![Posición](docs/img/03-posicion.png)

**Lote.** Lote interno y de proveedor, fabricación, caducidad con los días que le quedan en color,
y las acciones Bloquear y Liberar, cada una habilitada según el estado del lote.

![Lote](docs/img/04-lote.png)

---

## 4. Side effects

Al cambiar en borrador el peso o las unidades recibidas, el backend recalcula la desviación. Sin
side effects, la pantalla no se entera hasta guardar. Con ellos, el servicio declara qué campos
afectan a qué, y Fiori Elements vuelve a leer la posición al salir del campo.

En `p1-local` se declaran con `@Common.SideEffects`. En RAP van en la BDEF (`p1-rap/`):

```abap
side effects
{
  field QtyReceived affects $self;
  field WeightReceived affects $self;
  action acceptDeviation affects $self, entity _Receipt;
}
```

![Side effect en borrador](docs/img/05-side-effect.png)

Con 160 piezas y 1.000 kg, la desviación pasa a 33,33 % y Kg/pieza a 6,250 en rojo, sin guardar.

---

## 5. La columna Kg/pieza

Es la única extensión de código (modelo de programación flexible): un fragmento XML con un
`ObjectStatus` y un formatter que divide los kilos entre las unidades recibidas y colorea el
resultado frente al rango de peso por pieza del material. Fuera del rango, rojo: la panceta va de
3,5 a 5,5 kg por pieza.

P1 ya tiene esa regla (`validateWeightPlausibility`): 500 pollos y 6.500 kg son 13 kg por pieza, un
error de conteo o de báscula. Pero la validación salta al guardar. La columna avisa mientras se
teclea en borrador. **La regla sigue en el backend**; el front solo la enseña antes.

---

## 6. Calidad

- **Tests OPA5** contra el simulador (`npm run int-test`): 4 tests y 9 comprobaciones. La lista
  carga las entradas, se abre la que tiene desviación y se baja hasta su posición.
- **Recorrido completo contra `p1-local`**, el del GIF: editar en borrador con el side effect,
  descartar, aceptar la desviación con motivo, registrar la entrada y bloquear un lote.
- **Simulador** con datos exportados del servicio (`webapp/localService`), para que la app arranque
  sin ningún backend.
- **Dependencias de npm fijadas** en `package-lock.json`. Ver el apartado 9.

---

## 7. Qué NO está implementado

- **Los cambios de P1 no están activados en ningún sistema SAP.** El código de `p1-rap/` está
  escrito y revisado con abaplint, pero no se ha activado ni se han ejecutado sus tests. El trial de
  SAP BTP está fuera de servicio desde finales de noviembre de 2026 (SAP anunció el 10 de diciembre
  que vuelve en 2027, sin recuperar las cuentas existentes), y el ABAP Cloud Developer Trial en
  Docker se retiró el 17 de noviembre. Detalle en [`p1-rap/README.md`](p1-rap/README.md).
- **`p1-local` es un doble de pruebas, no P1.** Tiene borrador, recálculo de la desviación, totales
  al guardar y las cuatro acciones, pero no las validations de P1: en la réplica se puede guardar
  una posición con 13 kg por pieza. Tampoco el feature control de "Registrar entrada": en P1 se
  deshabilita mientras haya desviaciones sin aceptar; en la réplica el botón sigue activo y el
  registro se rechaza con un mensaje.
- **Fiori launchpad.** La integración en el launchpad de un ABAP environment pide licencia de
  cliente o partner. La app se abre desde su propia página.
- **Cantidad y unidad en la misma celda.** P1 guarda la unidad como texto, porque un ABAP environment
  independiente no tiene configuración de unidades de medida, y `@Semantics.quantity.unitOfMeasure`
  falla al leer. La unidad va en su propia columna y los grupos de campos lo compensan.
- **El lote se abre a pantalla completa.** El flexible column layout de Fiori Elements admite rutas
  de dos o tres columnas; el lote es el cuarto nivel.
- **En el simulador, las acciones no ejecutan ninguna lógica.**
- **Traducción, autorizaciones, analítica y app freestyle**, fuera de alcance.

Cada punto tiene su razón en [`docs/decisiones-tecnicas.md`](docs/decisiones-tecnicas.md).

---

## 8. Cómo ejecutarlo

Requiere Node.js 20 o superior. En cada carpeta, `npm ci` instala exactamente lo del
`package-lock.json`.

**Con la réplica de P1 (recomendado).** Dos terminales:

```bash
cd p1-local
npm ci
npm run watch
```

```bash
cd receiptmanage
npm ci
npm start
```

**Sin backend (simulador).** Datos de demostración, sin lógica:

```bash
cd receiptmanage
npm run start-mock
```

**Tests:** con la app parada, `npm run int-test` abre QUnit con los tests OPA5 contra el simulador.

**Contra P1 en un SAP BTP ABAP Environment**, cuando haya sistema: importar
[zgr-goods-receipt](https://github.com/alcaan16/zgr-goods-receipt) con abapGit, aplicar `p1-rap/`
(su README lo explica), activar y publicar el service binding `ZUI_GR_RECEIPT_O4`. Después:

```bash
cd receiptmanage
node ../tools/configure-abap.mjs ruta/a/la-service-key.json
npm start
```

El script solo lee la URL de la service key. El login se hace en el navegador (`reentranceTicket`).

---

## 9. Versiones de npm

Las dependencias se resolvieron con versiones publicadas antes del 15 de noviembre de 2026, por el
incidente de seguridad de SAP en GitHub de esa semana. Por eso el repositorio pide `npm ci` y no
`npm install`.

---

## 10. Estructura y documentación

| Carpeta o documento | Contenido |
|---|---|
| `receiptmanage/` | La app: `manifest.json`, extensión, simulador y tests OPA5 |
| `p1-local/` | Réplica en CAP del servicio de P1, la que se ejecuta hoy |
| [`p1-rap/`](p1-rap/) | Cambios para P1 en RAP, en formato abapGit y sin activar |
| `tools/` | Conexión a un ABAP environment, datos del simulador desde el servicio y capturas de este README |
| [`docs/decisiones-tecnicas.md`](docs/decisiones-tecnicas.md) | Decisiones, alternativas descartadas y limitaciones |

---

## Autor

**Ángel Alférez Castro**, SAP ABAP Developer (ABAP Cloud · BTP · CAP · Integration Suite)

Cinco certificaciones SAP en 2026: C_ABAPD (ABAP Cloud), C_CPE (CAP), C_CPI (Integration Suite),
C_FIORD (Fiori) y C_JSD (Joule Studio).

Ocho años en logística y supply chain en industria cárnica antes de dedicarme al desarrollo SAP.
