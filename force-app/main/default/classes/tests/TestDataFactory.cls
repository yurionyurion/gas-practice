@isTest
public class TestDataFactory {
    public static GasContract__c createContractWithReadings(String status, Integer readingCount, Boolean isUnbilled){
        Account acc = new Account(Name = 'テスト社');
        insert acc;
        GasContract__C contract = new GasContract__c(
            Account__c = acc.Id, Status__c = status, BaseFee__c = 1000, UnitPrice__c = 150
        );
        insert contract;
        List<MeterReading__c> readings = new List<MeterReading__c>();
        for (Integer i = 0; i < readingCount; i++){
            readings.add(new MeterReading__c(
                GasContract__c = contract.Id,
                ReadingDate__c = Date.today().addMonths(-i),
                Usage__c = 10 * (i + 1),
                BillingAmount__c = isUnbilled ? null : 5000
            ));
        }
        if (!readings.isEmpty()){
            insert readings;
        }
        return contract;
    }

}