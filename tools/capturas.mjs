// capturas.mjs · V1.0
// Saca las capturas del README con la app arrancada (npm start en la carpeta de
// la app). Usa el Chrome o el Edge instalados; el login a SAP lo hace el proxy
// local de la app, asi que el navegador de las capturas no necesita sesion.
//
// Uso, desde la carpeta tools (la primera vez, npm ci):
//   node capturas.mjs [http://localhost:8080]
//
// Deja en ../docs/img:
//   01-lista.png          lista de entradas con estados en texto y color
//   02-entrada.png        entrada con desviacion: cabecera y posiciones (dos columnas)
//   03-posicion.png       posicion: albaran, bascula y desviacion (tres columnas)
//   04-lote.png           lote a pantalla completa: estado y dias hasta caducidad
//   05-side-effect.png    modo edicion: peso cambiado, desviacion y kg/pieza recalculados
// Al terminar descarta el borrador, asi que no cambia ningun dato.

import puppeteer from "puppeteer-core";
import { existsSync } from "node:fs";
import { mkdir } from "node:fs/promises";
import path from "node:path";
import { fileURLToPath } from "node:url";

const base = (process.argv[2] ?? "http://localhost:8080").replace(/\/+$/, "");
const app = `${base}/index.html?sap-language=es&sap-ui-xx-viewCache=false`;
const outDir = path.join(path.dirname(fileURLToPath(import.meta.url)), "..", "docs", "img");

// Datos de demostracion de ZCL_GR_DATA_GENERATOR (P1)
const RECEIPT_WITH_DEVIATION = "En revisión";
const ITEM_WITH_DEVIATION = "Panceta de cerdo";
const SUPPLIER_BATCH = "L-CGQ-260801-3";
const NEW_WEIGHT = "1000";

const candidates = [
    process.env.CHROME_PATH,
    "C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe",
    "C:\\Program Files (x86)\\Google\\Chrome\\Application\\chrome.exe",
    "C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe",
    "C:\\Program Files\\Microsoft\\Edge\\Application\\msedge.exe",
    "/usr/bin/google-chrome",
    "/usr/bin/chromium"
].filter(Boolean);
const executablePath = candidates.find((candidate) => existsSync(candidate));
if (!executablePath) {
    console.error("No encuentro Chrome ni Edge. Indica la ruta con la variable CHROME_PATH.");
    process.exit(1);
}

const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
await mkdir(outDir, { recursive: true });

const browser = await puppeteer.launch({ executablePath, headless: true, args: ["--no-sandbox", "--lang=es-ES"] });
const page = await browser.newPage();

async function shot(name, width, height) {
    await page.setViewport({ width, height });
    await sleep(2500);
    // Sin foco ni raton encima: que no salgan tooltips en la captura
    await page.evaluate(() => document.activeElement && document.activeElement.blur && document.activeElement.blur());
    await page.mouse.move(2, 2);
    await sleep(500);
    await page.screenshot({ path: path.join(outDir, name) });
    console.log(`${name} (${width}x${height})`);
}

// Centro del primer elemento visible que cumple el filtro
async function centerOf(selector, text) {
    return page.evaluate((sel, txt) => {
        const element = [...document.querySelectorAll(sel)].find(
            (e) => e.offsetParent && (!txt || e.textContent.includes(txt))
        );
        if (!element) return null;
        element.scrollIntoView({ block: "center" });
        const r = element.getBoundingClientRect();
        return { x: r.x + r.width / 2, y: r.y + r.height / 2 };
    }, selector, text);
}

async function click(selector, text, label) {
    const point = await centerOf(selector, text);
    if (!point) throw new Error(`No encuentro ${label}`);
    await page.mouse.click(point.x, point.y);
    await sleep(4000);
}

// Abre una fila de tabla por su flecha de navegacion y comprueba que la URL cambia
async function openRow(text, label) {
    for (let attempt = 1; attempt <= 3; attempt++) {
        const before = page.url();
        const point = await page.evaluate((txt) => {
            const row = [...document.querySelectorAll("tr")].find((tr) => tr.offsetParent && tr.textContent.includes(txt));
            if (!row) return null;
            row.scrollIntoView({ block: "center" });
            const target = row.querySelector(".sapMListTblNavCol, .sapMLIBImgNav") ?? row;
            const r = target.getBoundingClientRect();
            return { x: r.x + r.width / 2, y: r.y + r.height / 2 };
        }, text);
        if (!point) throw new Error(`No encuentro ${label}`);
        await page.mouse.click(point.x, point.y);
        await sleep(4000);
        if (page.url() !== before) return;
    }
    throw new Error(`No se abre ${label}`);
}

async function clickButton(text) {
    const point = await page.evaluate((txt) => {
        const button = [...document.querySelectorAll("button")].find((b) => b.offsetParent && b.textContent.trim() === txt);
        if (!button) return null;
        const r = button.getBoundingClientRect();
        return { x: r.x + r.width / 2, y: r.y + r.height / 2 };
    }, text);
    if (!point) throw new Error(`No encuentro el boton "${text}"`);
    await page.mouse.click(point.x, point.y);
    await sleep(4000);
}

try {
    await page.setViewport({ width: 1600, height: 900 });
    await page.goto(app, { waitUntil: "networkidle0", timeout: 120000 });
    await sleep(3000);
    await shot("01-lista.png", 1600, 900);

    await openRow(RECEIPT_WITH_DEVIATION, `la entrada "${RECEIPT_WITH_DEVIATION}"`);
    await shot("02-entrada.png", 1600, 1000);

    await page.setViewport({ width: 1800, height: 1000 });
    await sleep(2500);
    await openRow(ITEM_WITH_DEVIATION, `la posicion "${ITEM_WITH_DEVIATION}"`);
    await shot("03-posicion.png", 1800, 1000);

    // La seccion de lotes se carga al llegar a ella: se salta con la barra de anclas
    await click(".sapMITBText", "Lotes", "la pestana Lotes");
    await openRow(SUPPLIER_BATCH, `el lote "${SUPPLIER_BATCH}"`);
    await shot("04-lote.png", 1600, 800);

    // Vuelta a la entrada, modo edicion y cambio de peso en la posicion
    await page.setViewport({ width: 1700, height: 1000 });
    await page.goto(app, { waitUntil: "networkidle0", timeout: 120000 });
    await sleep(3000);
    await openRow(RECEIPT_WITH_DEVIATION, `la entrada "${RECEIPT_WITH_DEVIATION}"`);
    await clickButton("Editar");
    const inputId = await page.evaluate((item) => {
        const headers = [...document.querySelectorAll("th")].filter((th) => th.offsetParent);
        const weightHeader = headers.find((th) => th.textContent.trim() === "Peso recibido");
        if (!weightHeader) return null;
        // En edicion el material es un campo de entrada y su texto no esta en la fila:
        // se busca entre las filas de la tabla de posiciones la que lo tiene como valor
        const rows = [...weightHeader.closest("table").querySelectorAll("tbody tr")].filter((tr) => tr.querySelector("input"));
        const row = rows.find((tr) => [...tr.querySelectorAll("input")].some((i) => i.value.includes(item))) ?? rows[0];
        if (!row) return null;
        const cell = row.children[weightHeader.cellIndex];
        const input = cell && cell.querySelector("input");
        return input ? input.id : null;
    }, ITEM_WITH_DEVIATION);
    if (!inputId) throw new Error("No encuentro el campo Peso recibido en modo edicion");
    await page.click(`[id="${inputId}"]`, { clickCount: 3 });
    await page.keyboard.type(NEW_WEIGHT);
    await page.keyboard.press("Tab");
    await sleep(6000);
    await shot("05-side-effect.png", 1700, 1000);

    // Descartar el borrador: no se cambia ningun dato
    await clickButton("Descartar borrador");
    await clickButton("Descartar");
    console.log("Borrador descartado");
} catch (error) {
    await page.screenshot({ path: path.join(outDir, "error.png") });
    console.error(`Error: ${error.message}. Captura del momento en docs/img/error.png`);
    process.exitCode = 1;
} finally {
    await browser.close();
}
