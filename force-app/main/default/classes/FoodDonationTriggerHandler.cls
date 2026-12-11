/**
 * Business rules for Food_Donation__c.
 *  - Quantity must be greater than 0
 *  - A new donation cannot already be expired
 *  - Status defaults to 'Pending'
 *  - A donation needs an NGO before it can be Confirmed / In Transit / Delivered
 *  - Delivered and Cancelled donations are final (status cannot change again)
 *  - After insert, a follow-up Task is created so someone arranges the pickup
 * Everything is bulk-safe: no SOQL or DML inside loops.
 */
public with sharing class FoodDonationTriggerHandler {

    private static final Set<String> NEEDS_NGO = new Set<String>{ 'Confirmed', 'In Transit', 'Delivered' };
    private static final Set<String> FINAL_STATUSES = new Set<String>{ 'Delivered', 'Cancelled' };

    public static void beforeInsert(List<Food_Donation__c> newList) {
        for (Food_Donation__c d : newList) {
            if (String.isBlank(d.Status__c)) {
                d.Status__c = 'Pending';
            }
            validateQuantity(d);
            if (d.Expiry_Date__c != null && d.Expiry_Date__c < Date.today()) {
                d.Expiry_Date__c.addError('Expiry date cannot be in the past.');
            }
            validateNgo(d);
        }
    }

    public static void beforeUpdate(List<Food_Donation__c> newList, Map<Id, Food_Donation__c> oldMap) {
        for (Food_Donation__c d : newList) {
            Food_Donation__c oldD = oldMap.get(d.Id);
            validateQuantity(d);
            validateNgo(d);
            if (FINAL_STATUSES.contains(oldD.Status__c) && d.Status__c != oldD.Status__c) {
                d.Status__c.addError('A ' + oldD.Status__c + ' donation can no longer change status.');
            }
        }
    }

    public static void afterInsert(List<Food_Donation__c> newList) {
        List<Task> tasks = new List<Task>();
        for (Food_Donation__c d : newList) {
            tasks.add(new Task(
                WhatId       = d.Id,
                Subject      = 'Arrange pickup for ' + d.Donor_Name__c + ' (' + d.Quantity_Kg__c + ' kg)',
                ActivityDate = d.Expiry_Date__c == null ? Date.today() : d.Expiry_Date__c.addDays(-1),
                Priority     = 'High',
                Status       = 'Not Started'
            ));
        }
        insert tasks;   // one DML statement for the whole batch
    }

    // ---------- helpers ----------
    private static void validateQuantity(Food_Donation__c d) {
        if (d.Quantity_Kg__c == null || d.Quantity_Kg__c <= 0) {
            d.Quantity_Kg__c.addError('Quantity must be greater than 0.');
        }
    }

    private static void validateNgo(Food_Donation__c d) {
        if (NEEDS_NGO.contains(d.Status__c) && String.isBlank(d.NGO_Name__c)) {
            d.NGO_Name__c.addError('Please enter an NGO before setting status to ' + d.Status__c + '.');
        }
    }
}
