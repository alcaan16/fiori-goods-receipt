// split-mock-data.mjs · V1.0
// Convierte los datos exportados del servicio ZUI_GR_RECEIPT_O4 en un archivo
// por entidad para el mockserver de SAP Fiori tools
// (webapp/localService/mainService/data/<EntitySet>.json).
//
// Uso, desde la carpeta de la app:
//   node ../tools/split-mock-data.mjs <carpeta-de-exportacion>
//
// La carpeta de exportacion contiene:
//   Receipt.json  -> Receipt?$expand=_Item($expand=_Batch)
//   y, si se han exportado, Supplier.json, Material.json,
//   DeviationReason.json y UnitOfMeasure.json

import { readFile, writeFile, mkdir } from "node:fs/promises";
import { existsSync } from "node:fs";
import path from "node:path";

const exportDir = process.argv[2];
if (!exportDir) {
    console.error("Uso: node ../tools/split-mock-data.mjs <carpeta-de-exportacion>");
    process.exit(1);
}

const targetDir = path.join("webapp", "localService", "mainService", "data");

// Quita las anotaciones de OData (@odata.context, @odata.etag...) y,
// si se indica, una propiedad de navegacion
function clean(entity, navigation) {
    const result = {};
    for (const [key, value] of Object.entries(entity)) {
        if (key.startsWith("@") || key === navigation) {
            continue;
        }
        result[key] = value;
    }
    return result;
}

async function readValue(fileName) {
    const file = path.join(exportDir, fileName);
    if (!existsSync(file)) {
        return null;
    }
    const content = JSON.parse(await readFile(file, "utf8"));
    return Array.isArray(content) ? content : content.value;
}

async function write(entitySet, rows) {
    await writeFile(path.join(targetDir, `${entitySet}.json`), JSON.stringify(rows, null, 2) + "\n", "utf8");
    console.log(`${entitySet}.json: ${rows.length} registros`);
}

await mkdir(targetDir, { recursive: true });

const receipts = await readValue("Receipt.json");
if (!receipts) {
    console.error(`No encuentro ${path.join(exportDir, "Receipt.json")}`);
    process.exit(1);
}

const items = [];
const batches = [];
for (const receipt of receipts) {
    for (const item of receipt._Item ?? []) {
        for (const batch of item._Batch ?? []) {
            batches.push(clean(batch));
        }
        items.push(clean(item, "_Batch"));
    }
}

await write("Receipt", receipts.map((receipt) => clean(receipt, "_Item")));
await write("Item", items);
await write("Batch", batches);

for (const entitySet of ["Supplier", "Material", "DeviationReason", "UnitOfMeasure"]) {
    const rows = await readValue(`${entitySet}.json`);
    if (rows) {
        await write(entitySet, rows.map((row) => clean(row)));
    }
}
