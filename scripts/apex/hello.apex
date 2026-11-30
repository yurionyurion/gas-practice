Id targetAccountId = '001gL00002BtKMyQAN';
try {
    List<MeterReading__c> updated = GasBillingService.calculateUnbilledReadings(targetAccountId);
    System.debug('更新成功件数: ' + updated.size());
} catch (DmlException e) {
    System.debug('エラー原因の項目名: ' + e.getDmlFieldNames(0));
    System.debug('エラー詳細: ' + e.getDmlMessage(0));
}