# p1-rap · Cambios de P1 para la interfaz

Lo que el servicio RAP de [zgr-goods-receipt](https://github.com/alcaan16/zgr-goods-receipt) (P1)
necesita para la app Fiori Elements de este repositorio. Los archivos están en formato abapGit y con
la misma ruta que en el repositorio de P1 (`src/...`), para copiarlos encima tal cual.

> **Estado: escrito y sin activar.** El código está revisado con
> [abaplint](https://abaplint.org) y las dependencias de ABAP Cloud (0 problemas), pero no se ha
> activado en ningún sistema SAP ni se han ejecutado sus tests. El trial de SAP BTP está fuera de
> servicio desde finales de noviembre de 2026: SAP anunció el 10 de diciembre que vuelve en 2027, sin
> recuperar las cuentas existentes. El ABAP Cloud Developer Trial en Docker, la otra opción gratuita,
> se retiró el 17 de noviembre. Mientras tanto, la app se ejecuta contra `p1-local`, que reproduce
> en CAP lo que estos cambios exponen.

---

## Qué cambia

| Objeto | Cambio |
|---|---|
| `ZCL_GR_UI_PRESENTATION` (nueva) | Texto y color de cada estado (entrada, posición y lote), días hasta caducidad con su color y peso medio por pieza. Sin dependencias, con 14 tests de ABAP Unit |
| `ZCL_GR_RECEIPT_VE`, `ZCL_GR_ITEM_VE`, `ZCL_GR_BATCH_VE` (nuevas) | Clases de cálculo de los elementos virtuales (`IF_SADL_EXIT_CALC_ELEMENT_READ`). Solo delegan en `ZCL_GR_UI_PRESENTATION` |
| `ZC_GRReceiptTP`, `ZC_GRItemTP`, `ZC_GRBatchTP` | Elementos virtuales de texto, color, días hasta caducidad y peso medio por pieza; etiquetas de campo (`@EndUserText.label`); rango de peso por pieza del material y texto del motivo de desviación |
| Metadata extensions de las tres proyecciones | Colores de estado, texto en lugar de código, cabecera de la entrada, grupos de campos "Albarán", "Báscula" y "Desviación", y lotes ordenados por caducidad |
| `ZI_GRDeviationReason` | Descripción como texto del motivo, para el desplegable del diálogo |
| `ZR_GRReceiptTP` (BDEF) | Side effects: las cantidades afectan a la posición y `acceptDeviation` a la posición y a la entrada |
| `ZC_GRReceiptTP` (BDEF) | `use side effects` |

Con estos cambios, P1 pasaría de 32 a 46 tests de ABAP Unit.

## Por qué elementos virtuales

Una projection view de RAP no admite una expresión `case`, y calcular el texto en las vistas R obliga
a llevar los campos a las tablas de draft. Los elementos virtuales funcionan igual en borrador y en
activo, y no publican ninguna entidad nueva: el intento anterior, con una entidad de textos, rompía
la preview con `Key fields of entities ZI_GRSTATUS and ZC_GRRECEIPTTP do not match`. Detalle en
[`docs/decisiones-tecnicas.md`](../docs/decisiones-tecnicas.md).

## Cómo aplicarlo, cuando haya sistema

1. En una copia de P1, crear una rama, copiar `p1-rap/src` encima de `src` y subirla.
2. En ADT, vincular el repositorio con abapGit en esa rama, hacer pull y activar.
3. ABAP Unit sobre el paquete raíz (46 tests) y ATC.
4. Publicar el service binding `ZUI_GR_RECEIPT_O4` y conectar la app con `tools/configure-abap.mjs`.

Lo primero que hay que mirar al activar, porque es lo que no se ha podido probar fuera de un sistema:
el texto de estado servido desde un elemento virtual, el facet de lotes con presentation variant y
la sintaxis de los side effects.
