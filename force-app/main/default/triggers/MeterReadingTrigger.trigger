trigger MeterReadingTrigger on MeterReading__c (before insert, before update, after insert, after update) {
    if (Trigger.isBefore && (Trigger.isInsert || Trigger.isUpdate)) {
        MeterReadingTriggerHandler.setBillingAmount(Trigger.new);
    }
    if (Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate)) {
        MeterReadingTriggerHandler.updateLastReadingDate(Trigger.new);
    }
}