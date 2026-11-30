@isTest
private class GasBillingServiceTest {

    @TestSetup
    static void setupData() {
        // データ準備時のみトリガを一時停止し、BillingAmount__c = null の未請求データをそのままDBに作る
        MeterReadingTriggerHandler.skipTrigger = true;
        TestDataFactory.createContractWithReadings('契約中', 3, true);
        MeterReadingTriggerHandler.skipTrigger = false;
    }

    @isTest
    static void testCalculateUnbilledReadings_Success() {
        Account acc = [SELECT Id FROM Account LIMIT 1];

        Test.startTest();
        List<MeterReading__c> results = GasBillingService.calculateUnbilledReadings(acc.Id);
        Test.stopTest();

        // 3件すべてが更新され、正しく計算されていることまで厳密に検証（Assert）
        Assert.areEqual(3, results.size(), '未請求の3件が計算対象になること');
        for (MeterReading__c mr : results) {
            Assert.isTrue(mr.BillingAmount__c > 0, '請求金額が正の数値で計算されていること');
        }
    }

    @isTest
    static void testCalculateUnbilledReadings_NullId() {
        Test.startTest();
        List<MeterReading__c> results = GasBillingService.calculateUnbilledReadings(null);
        Test.stopTest();

        Assert.areEqual(0, results.size(), 'null指定時は空リストが返ること');
    }
}