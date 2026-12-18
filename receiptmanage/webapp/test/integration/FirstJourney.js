// FirstJourney.js · V1.0
// Recorrido basico contra el simulador (npm run int-test): la lista carga las
// dos entradas de demostracion, se abre la que tiene desviacion y se baja
// hasta su posicion. Las acciones de RAP no se prueban aqui: en el simulador
// no se ejecuta la logica de P1.
sap.ui.define([
    "sap/ui/test/opaQunit",
    "./pages/JourneyRunner"
], function (opaTest, runner) {
    "use strict";

    function journey() {
        QUnit.module("Entradas de mercancía");

        opaTest("La lista arranca con las entradas de demostración", function (Given, When, Then) {
            Given.iStartMyApp();
            Then.onTheReceiptListGenerated.iSeeThisPage();
            Then.onTheReceiptListGenerated.onTable().iCheckRows(2);
        });

        opaTest("Se abre la entrada con desviación", function (Given, When, Then) {
            // Orden por defecto: numero de entrada descendente, la 0000000002 primero
            When.onTheReceiptListGenerated.onTable().iPressRow(0);
            Then.onTheReceiptObjectPageGenerated.iSeeThisPage();
            Then.onTheReceiptObjectPageGenerated.onTable({ property: "_Item" }).iCheckRows(1);
        });

        opaTest("Se baja hasta la posición", function (Given, When, Then) {
            When.onTheReceiptObjectPageGenerated.onTable({ property: "_Item" }).iPressRow(0);
            Then.onTheItemObjectPageGenerated.iSeeThisPage();
        });

        opaTest("Cierre", function (Given) {
            Given.iTearDownMyApp();
        });
    }

    runner.run([journey]);
});
