@IsTest
private class FoodDonationTriggerHandlerTest {

    private static Food_Donation__c build(String donor, Decimal kg, Date expiry) {
        return new Food_Donation__c(Donor_Name__c = donor, Quantity_Kg__c = kg, Expiry_Date__c = expiry);
    }

    @IsTest
    static void insertSetsDefaultStatusAndCreatesTask() {
        Test.startTest();
        insert build('Fresh Mart', 25, Date.today().addDays(3));
        Test.stopTest();

        Food_Donation__c d = [SELECT Id, Status__c FROM Food_Donation__c LIMIT 1];
        System.assertEquals('Pending', d.Status__c, 'Status should default to Pending');
        System.assertEquals(1, [SELECT COUNT() FROM Task WHERE WhatId = :d.Id], 'A follow-up task should exist');
    }

    @IsTest
    static void bulkInsertOf200WorksWithoutLimits() {
        List<Food_Donation__c> list200 = new List<Food_Donation__c>();
        for (Integer i = 0; i < 200; i++) {
            list200.add(build('Donor ' + i, 5, Date.today().addDays(2)));
        }
        Test.startTest();
        insert list200;
        Test.stopTest();
        System.assertEquals(200, [SELECT COUNT() FROM Food_Donation__c]);
        System.assertEquals(200, [SELECT COUNT() FROM Task]);
    }

    @IsTest
    static void pastExpiryIsRejected() {
        Database.SaveResult sr = Database.insert(build('Old Stock', 10, Date.today().addDays(-1)), false);
        System.assert(!sr.isSuccess(), 'Past expiry date must fail');
        System.assert(sr.getErrors()[0].getMessage().contains('past'));
    }

    @IsTest
    static void zeroQuantityIsRejected() {
        Database.SaveResult sr = Database.insert(build('Nobody', 0, Date.today().addDays(2)), false);
        System.assert(!sr.isSuccess(), 'Zero quantity must fail');
    }

    @IsTest
    static void confirmingNeedsAnNgo() {
        Food_Donation__c d = build('Daily Needs', 12, Date.today().addDays(4));
        insert d;

        d.Status__c = 'Confirmed';
        Database.SaveResult noNgo = Database.update(d, false);
        System.assert(!noNgo.isSuccess(), 'Confirming without an NGO must fail');

        d.NGO_Name__c = 'Roti Foundation';
        Database.SaveResult withNgo = Database.update(d, false);
        System.assert(withNgo.isSuccess(), 'Confirming with an NGO should work');
    }

    @IsTest
    static void deliveredDonationIsFinal() {
        Food_Donation__c d = build('Bakery Plus', 8, Date.today().addDays(2));
        d.NGO_Name__c = 'Aahar Seva Trust';
        insert d;

        d.Status__c = 'Delivered';
        update d;

        d.Status__c = 'Pending';
        Database.SaveResult sr = Database.update(d, false);
        System.assert(!sr.isSuccess(), 'Delivered donation cannot change status again');
    }
}
