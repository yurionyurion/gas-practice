public with sharing class GasBillingService {
        public static List<MeterReading__c> calculateUnbilledReadings(Id accountId){
        if (accountId == null){
            return new List<MeterReading__c>();
        }
        List<MeterReading__c> reading = [ 
            SELECT Id, GasContract__r.BaseFee__c, GasContract__r.UnitPrice__c, Usage__c, BillingAmount__c 
            FROM MeterReading__c
            WHERE GasContract__r.Account__c = :accountId AND GasContract__r.Status__c = '契約中'
                AND BillingAmount__c = null
        ];
        List<MeterReading__c> toUpdate = new List<MeterReading__c>();
        for (MeterReading__c mr : reading){
            Decimal baseFee = mr.GasContract__r.BaseFee__c == null ? 0 : mr.GasContract__r.BaseFee__c;
            Decimal unitPrice = mr.GasContract__r.UnitPrice__c == null ? 0 : mr.GasContract__r.UnitPrice__c;
            Decimal usage = mr.Usage__c == null ? 0 : mr.Usage__c;
            Decimal amount = (baseFee + (usage * unitPrice)).setScale(0, RoundingMode.HALF_UP);

            toUpdate.add(new MeterReading__c(Id = mr.Id, BillingAmount__c = amount));
        }
        if (!toUpdate.isEmpty()){
            update toUpdate;
        }
        return toUpdate;

    }
}