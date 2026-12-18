// configure-abap.mjs · V1.1
// Conecta la app a un SAP BTP ABAP Environment con P1 a partir de su service key.
// Solo lee la URL del sistema: no copia ni escribe ninguna credencial.
//
// Uso, desde la carpeta de la app:
//   node ../tools/configure-abap.mjs <ruta-de-la-service-key.json>
//
// Hace cuatro cosas:
//   1. Guarda la configuracion actual (replica CAP en localhost:4004) como ui5-cap.yaml.
//   2. Reescribe ui5.yaml para que el proxy vaya al sistema ABAP con reentranceTicket.
//   3. Crea ui5-deploy.yaml para desplegar la app como ZGR_RECEIPT_UI en el paquete ZGR_RECEIPT_UI.
//   4. Ajusta los scripts de package.json: start (P1), start-cap, start-mock, deploy y undeploy.

import { readFile, writeFile } from "node:fs/promises";
import { existsSync } from "node:fs";

const APP_NAME = "ZGR_RECEIPT_UI";
const APP_PACKAGE = "ZGR_RECEIPT_UI";
const OPEN = "index.html?sap-ui-xx-viewCache=false";

const keyPath = process.argv[2];
if (!keyPath) {
    console.error("Uso: node ../tools/configure-abap.mjs <ruta-de-la-service-key.json>");
    process.exit(1);
}

const key = JSON.parse(await readFile(keyPath, "utf8"));
const url = (key.url ?? "").replace(/\/+$/, "");
if (!/^https:\/\/[^/]+\.abap\.[^/]+\.hana\.ondemand\.com$/.test(url)) {
    console.error(`La service key no trae una URL de ABAP environment reconocible: "${url}"`);
    process.exit(1);
}

if (!existsSync("ui5.yaml")) {
    console.error("Ejecuta el script desde la carpeta de la app (donde esta ui5.yaml).");
    process.exit(1);
}

// 1. Copia de la configuracion de la replica CAP
if (!existsSync("ui5-cap.yaml")) {
    const cap = (await readFile("ui5.yaml", "utf8")).replace("# ui5.yaml · V1.0", "# ui5-cap.yaml · V1.0 (replica CAP de P1 en localhost:4004)");
    await writeFile("ui5-cap.yaml", cap, "utf8");
    console.log("ui5-cap.yaml: configuracion de la replica CAP guardada");
}

// 2. ui5.yaml contra el sistema ABAP
let ui5 = await readFile("ui5.yaml", "utf8");
ui5 = ui5.replace(/# ui5(-cap)?\.yaml · V[\d.]+.*\n/, "# ui5.yaml · V1.1 (P1 en el ABAP environment)\n");
ui5 = ui5.replace(
    /        backend:\n          - path: \/sap\n            url: .*\n(            authenticationType: .*\n)?/,
    `        backend:\n          - path: /sap\n            url: ${url}\n            authenticationType: reentranceTicket\n`
);
await writeFile("ui5.yaml", ui5, "utf8");
console.log(`ui5.yaml: backend ${url} con reentranceTicket`);

// 3. ui5-deploy.yaml
const deploy = `# ui5-deploy.yaml · V1.0
# yaml-language-server: $schema=https://sap.github.io/ui5-tooling/schema/ui5.yaml.json

specVersion: "4.0"
metadata:
  name: zgr.receiptmanage
type: application
builder:
  resources:
    excludes:
      - /test/**
      - /localService/**
  customTasks:
    - name: deploy-to-abap
      afterTask: generateCachebusterInfo
      configuration:
        target:
          url: ${url}
          authenticationType: reentranceTicket
        app:
          name: ${APP_NAME}
          description: Entradas de mercancia (fiori-goods-receipt)
          package: ${APP_PACKAGE}
          transport: ""
        exclude:
          - /test/
`;
await writeFile("ui5-deploy.yaml", deploy, "utf8");
console.log(`ui5-deploy.yaml: ${APP_NAME} en el paquete ${APP_PACKAGE}`);

// 4. Scripts
const pkg = JSON.parse(await readFile("package.json", "utf8"));
pkg.scripts = {
    ...pkg.scripts,
    start: `fiori run --open "${OPEN}"`,
    "start-cap": `fiori run --config ./ui5-cap.yaml --open "${OPEN}"`,
    "start-mock": `fiori run --config ./ui5-mock.yaml --open "${OPEN}"`,
    deploy: "npm run build && fiori deploy --config ui5-deploy.yaml",
    undeploy: "fiori undeploy --config ui5-deploy.yaml"
};
await writeFile("package.json", JSON.stringify(pkg, null, 2) + "\n", "utf8");
console.log("package.json: start (P1), start-cap, start-mock, deploy y undeploy");

console.log("\nListo. Guarda la service key fuera del repo: no se sube nunca a GitHub.");
