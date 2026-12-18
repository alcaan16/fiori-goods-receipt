sap.ui.define([
    "sap/fe/test/JourneyRunner",
	"zgr/receiptmanage/test/integration/pages/ReceiptList.gen",
	"zgr/receiptmanage/test/integration/pages/ReceiptObjectPage.gen",
	"zgr/receiptmanage/test/integration/pages/ItemObjectPage.gen"
], function (JourneyRunner, ReceiptListGenerated, ReceiptObjectPageGenerated, ItemObjectPageGenerated) {
    'use strict';

    const runner = new JourneyRunner({
        launchUrl: sap.ui.require.toUrl('zgr/receiptmanage') + '/index.html?sap-language=es',
        pages: {
			onTheReceiptListGenerated: ReceiptListGenerated,
			onTheReceiptObjectPageGenerated: ReceiptObjectPageGenerated,
			onTheItemObjectPageGenerated: ItemObjectPageGenerated
        },
        opaConfig: { autoWait: true },
        async: true
    });

    return runner;
});

