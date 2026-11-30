public with sharing class MeterReadingTriggerHandler {

    public static Boolean skipTrigger = false;

    public static void setBillingAmount(List<MeterReading__c> newList){
        if (skipTrigger) {
            return;
        }
        Set<Id> contractIds = new Set<Id>();
        for (MeterReading__c mr : newList){
            if (mr.GasContract__c != null && mr.BillingAmount__c == null){
                contractIds.add(mr.GasContract__c);
            }
        }
        if (contractIds.isEmpty()){
            return;
        }
        Map<Id, GasContract__c> contractMap = new Map<Id, GasContract__c>(
            [SELECT Id,  BaseFee__c, UnitPrice__c FROM GasContract__c WHERE Id IN :contractIds]
        );
        for (MeterReading__c mr : newList){
            if (mr.GasContract__c == null || mr.BillingAmount__c != null){
                continue;
            }
            GasContract__c gasContract = contractMap.get(mr.GasContract__c);
            if (gasContract == null){
                continue;
            }
            Decimal baseFee = gasContract.BaseFee__c != null ? gasContract.BaseFee__c : 0;
            Decimal unitPrice = gasContract.UnitPrice__c == null ? 0 : gasContract.UnitPrice__c;
            Decimal usage = mr.Usage__c == null ? 0 : mr.Usage__c;
            Decimal amount = (baseFee + (usage * unitPrice)).setScale(0, RoundingMode.HALF_UP);
            mr.BillingAmount__c = amount;
        }

    }
    public static void updateLastReadingDate(List<MeterReading__c> newList){
        if (skipTrigger) {
            return;
        }
        Set<Id> contractIds = new Set<Id>();
        for (MeterReading__c mr : newList){
            if (mr.GasContract__c != null){
                contractIds.add(mr.GasContract__c);
            }
        }
        if (contractIds.isEmpty()){
            return;
        }
        List<AggregateResult> results = [
            SELECT GasContract__c contractId, MAX(ReadingDate__c) maxDate
            FROM MeterReading__c
            WHERE GasContract__c IN :contractIds GROUP BY GasContract__c
        ];
        List<GasContract__c> contractsToUpdate = new List<GasContract__c>();
        for (AggregateResult ar : results){
            Id contractId = (Id)ar.get('contractId');
            Date maxDate = (Date)ar.get('maxDate');
            contractsToUpdate.add(new GasContract__c(Id = contractId, LastMeterReadingDate__c = maxDate));
        }
        if (!contractsToUpdate.isEmpty()){
            update contractsToUpdate;
        }
    }
}