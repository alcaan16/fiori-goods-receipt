// WeightPerPiece.js · V1.0
sap.ui.define(["sap/ui/core/format/NumberFormat"], function (NumberFormat) {
    "use strict";

    // OData V4 entrega los Edm.Decimal como texto ("6500.000")
    function weightPerPiece(weight, quantity) {
        var kilos = parseFloat(weight);
        var pieces = parseFloat(quantity);
        if (isNaN(kilos) || isNaN(pieces) || pieces <= 0) {
            return null;
        }
        return kilos / pieces;
    }

    var numberFormat = NumberFormat.getFloatInstance({
        minFractionDigits: 3,
        maxFractionDigits: 3
    });

    return {
        formatText: function (weight, quantity) {
            var value = weightPerPiece(weight, quantity);
            return value === null ? "" : numberFormat.format(value);
        },

        // Fuera del rango del material: rojo. Dentro: verde.
        // Sin rango definido (material de peso fijo): sin color.
        formatState: function (weight, quantity, min, max) {
            var value = weightPerPiece(weight, quantity);
            var low = parseFloat(min);
            var high = parseFloat(max);
            if (value === null || isNaN(low) || isNaN(high) || high <= 0) {
                return "None";
            }
            return value < low || value > high ? "Error" : "Success";
        }
    };
});
