// refresh-from-backend.mjs · V1.0
// Con la app arrancada (npm start), saca del backend real todo lo que el
// simulador necesita, a traves del proxy local de la app (que ya gestiona el login):
//   1. $metadata -> webapp/localService/mainService/metadata.xml
//   2. namespace del servicio -> webapp/annotations/annotation.xml
//   3. datos de demostracion -> ../export/*.json y, separados, al simulador
//
// Uso, desde la carpeta de la app y con npm start en marcha en otra ventana:
//   node ../tools/refresh-from-backend.mjs [http://localhost:8080]

import { readFile, writeFile, mkdir } from "node:fs/promises";
import { spawnSync } from "node:child_process";
import path from "node:path";
import { fileURLToPath } from "node:url";

const base = (process.argv[2] ?? "http://localhost:8080").replace(/\/+$/, "");
const manifest = JSON.parse(await readFile("webapp/manifest.json", "utf8"));
const servicePath = manifest["sap.app"].dataSources.mainService.uri.replace(/\/?$/, "/");
const service = `${base}${servicePath}`;

async function get(relative, accept = "application/json") {
    const response = await fetch(service + relative, { headers: { Accept: accept } });
    if (!response.ok) {
        throw new Error(`${response.status} ${response.statusText} en ${service + relative}`);
    }
    return accept === "application/json" ? response.json() : response.text();
}

// 1. Metadata
const metadata = await get("$metadata", "application/xml");
await writeFile("webapp/localService/mainService/metadata.xml", metadata, "utf8");
console.log(`metadata.xml: ${metadata.length} caracteres`);

// 2. Namespace del esquema que tiene el EntityContainer
const schemas = [...metadata.matchAll(/<Schema[^>]*Namespace="([^"]+)"[^>]*>([\s\S]*?)<\/Schema>/g)];
const container = schemas.find(([, , body]) => body.includes("<EntityContainer"));
if (!container) {
    throw new Error("No encuentro el EntityContainer en el $metadata");
}
const namespace = container[1];
const annotationFile = "webapp/annotations/annotation.xml";
let annotation = await readFile(annotationFile, "utf8");
annotation = annotation.replace(
    /(<edmx:Reference Uri="[^"]*\$metadata">\s*<edmx:Include Namespace=")[^"]+(")/,
    `$1${namespace}$2`
);
await writeFile(annotationFile, annotation, "utf8");
console.log(`annotation.xml: namespace ${namespace}`);

// 3. Datos de demostracion (solo activos, sin borradores)
const exportDir = path.join("..", "export");
await mkdir(exportDir, { recursive: true });
const receipts = await get("Receipt?$filter=IsActiveEntity%20eq%20true&$expand=_Item($expand=_Batch)");
await writeFile(path.join(exportDir, "Receipt.json"), JSON.stringify(receipts, null, 2), "utf8");
for (const entitySet of ["Supplier", "Material", "DeviationReason", "UnitOfMeasure"]) {
    const rows = await get(entitySet);
    await writeFile(path.join(exportDir, `${entitySet}.json`), JSON.stringify(rows, null, 2), "utf8");
}
console.log(`export: ${receipts.value.length} entradas y los cuatro maestros`);

const split = path.join(path.dirname(fileURLToPath(import.meta.url)), "split-mock-data.mjs");
const result = spawnSync(process.execPath, [split, exportDir], { stdio: "inherit" });
process.exit(result.status ?? 1);
