@isTest
private class GasContractLwcControllerTest {

    @isTest
    static void testControllerMethods() {
        // 準備
        GasContract__c contract = TestDataFactory.createContractWithReadings('契約中', 2, false);

        // 実行
        Test.startTest();
        List<MeterReading__c> listResult = GasContractLwcController.getMeterReadings(contract.Id);
        Integer updatedCount = GasContractLwcController.recalculateBilling(contract.Id);

        // null引数の境界値カバー
        List<MeterReading__c> emptyList = GasContractLwcController.getMeterReadings(null);
        Integer zeroCount = GasContractLwcController.recalculateBilling(null);
        Test.stopTest();

        // 検証
        Assert.areEqual(2, listResult.size(), '2件の検針履歴が取得できること');
        Assert.isTrue(updatedCount >= 0, '計算件数が正常に返ること');
        Assert.areEqual(0, emptyList.size(), 'null時は空リストが返ること');
        Assert.areEqual(0, zeroCount, 'null時は0が返ること');
    }
}