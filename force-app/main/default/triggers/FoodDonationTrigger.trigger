/**
 * One trigger per object: it only routes events to the handler class.
 * All logic lives in FoodDonationTriggerHandler so it is easy to test.
 */
trigger FoodDonationTrigger on Food_Donation__c (before insert, before update, after insert) {
    if (Trigger.isBefore && Trigger.isInsert) {
        FoodDonationTriggerHandler.beforeInsert(Trigger.new);
    } else if (Trigger.isBefore && Trigger.isUpdate) {
        FoodDonationTriggerHandler.beforeUpdate(Trigger.new, Trigger.oldMap);
    } else if (Trigger.isAfter && Trigger.isInsert) {
        FoodDonationTriggerHandler.afterInsert(Trigger.new);
    }
}
