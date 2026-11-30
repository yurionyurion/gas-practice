public with sharing class GasContractLwcController {
    @AuraEnabled(cacheable=true)
    public static List<MeterReading__c> getMeterReadings(Id contractId){
        if (contractId == null){
            return new List<MeterReading__c>();
        }
        return [
            SELECT Id, Name, ReadingDate__c, Usage__c, BillingAmount__c
            FROM MeterReading__c
            WHERE GasContract__c = :contractId
            ORDER BY ReadingDate__c DESC
        ];
    }

    @AuraEnabled
    public static Integer recalculateBilling(Id contractId){
        if (contractId == null){
            return 0;
        }
        GasContract__c contract = [
            SELECT ID, Account__C
            FROM GasContract__c
            WHERE Id = :contractId
            LIMIT 1
        ];
        List<MeterReading__c> updated = GasBillingService.calculateUnbilledReadings(contract.Account__c);
        return updated.size();
    } 
}