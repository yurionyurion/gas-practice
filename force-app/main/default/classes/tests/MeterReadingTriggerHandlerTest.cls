@isTest
private class MeterReadingTriggerHandlerTest {

    @isTest
    static void testBulkInsertAndParentUpdate() {
        // 1. 準備：取引先とガス契約を作成
        Account acc = new Account(Name = 'バルクテスト顧客');
        insert acc;

        GasContract__c contract = new GasContract__c(
            Account__c = acc.Id,
            Status__c = '契約中',
            BaseFee__c = 1000,
            UnitPrice__c = 100
        );
        insert contract;

        // 2. バルクテスト：ガバナ制限検証のため200件の検針履歴を一括作成
        Date latestExpectedDate = Date.today();
        List<MeterReading__c> bulkReadings = new List<MeterReading__c>();
        for (Integer i = 0; i < 200; i++) {
            bulkReadings.add(new MeterReading__c(
                GasContract__c = contract.Id,
                ReadingDate__c = latestExpectedDate.addDays(-i), // i=0 が最新日
                Usage__c = 10, // 計算期待値: 1000 + (10 * 100) = 2000
                BillingAmount__c = null
            ));
        }

        // 3. 実行：200件一括INSERT（トリガ発火）
        Test.startTest();
        insert bulkReadings;
        Test.stopTest();

        // 4. 検証①：200件すべてに請求金額が自動計算されていること
        List<MeterReading__c> insertedReadings = [
            SELECT BillingAmount__c FROM MeterReading__c WHERE GasContract__c = :contract.Id
        ];
        Assert.areEqual(200, insertedReadings.size(), '200件すべて登録されていること');
        for (MeterReading__c mr : insertedReadings) {
            Assert.areEqual(2000, mr.BillingAmount__c, '自動計算された請求金額が2000円であること');
        }

        // 5. 検証②：親（ガス契約）の最新検針日が最も新しい日付に更新されていること
        GasContract__c updatedContract = [
            SELECT LastMeterReadingDate__c FROM GasContract__c WHERE Id = :contract.Id
        ];
        Assert.areEqual(latestExpectedDate, updatedContract.LastMeterReadingDate__c, '親の最新検針日が更新されていること');
    }

    @isTest
    static void testManualBillingAmountNotOverwritten() {
        // 境界値テスト：すでに請求金額が手入力されているレコードは上書きしないこと
        Account acc = new Account(Name = '手入力確認顧客');
        insert acc;

        GasContract__c contract = new GasContract__c(
            Account__c = acc.Id,
            Status__c = '契約中',
            BaseFee__c = 1000,
            UnitPrice__c = 100
        );
        insert contract;

        MeterReading__c manualReading = new MeterReading__c(
            GasContract__c = contract.Id,
            ReadingDate__c = Date.today(),
            Usage__c = 10,
            BillingAmount__c = 9999 // 手入力値
        );

        Test.startTest();
        insert manualReading;
        Test.stopTest();

        MeterReading__c result = [SELECT BillingAmount__c FROM MeterReading__c WHERE Id = :manualReading.Id];
        Assert.areEqual(9999, result.BillingAmount__c, '手入力された請求金額は上書きされないこと');
    }
}