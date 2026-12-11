@IsTest
private class FoodDonationControllerTest {

    @TestSetup
    static void setup() {
        insert new List<Food_Donation__c>{
            new Food_Donation__c(Donor_Name__c = 'A', Quantity_Kg__c = 10, Expiry_Date__c = Date.today().addDays(2)),
            new Food_Donation__c(Donor_Name__c = 'B', Quantity_Kg__c = 20, Expiry_Date__c = Date.today().addDays(5)),
            new Food_Donation__c(Donor_Name__c = 'C', Quantity_Kg__c = 5,  Expiry_Date__c = Date.today().addDays(1),
                                 Status__c = 'Cancelled')
        };
    }

    @IsTest
    static void getDonationsReturnsAllOrFiltered() {
        System.assertEquals(3, FoodDonationController.getDonations('All').size());
        System.assertEquals(3, FoodDonationController.getDonations(null).size());
        System.assertEquals(2, FoodDonationController.getDonations('Pending').size());
        System.assertEquals(1, FoodDonationController.getDonations('Cancelled').size());
    }

    @IsTest
    static void donationsAreSortedByEarliestExpiry() {
        List<Food_Donation__c> rows = FoodDonationController.getDonations('All');
        System.assertEquals('C', rows[0].Donor_Name__c, 'Earliest expiry should be first');
    }

    @IsTest
    static void kgByStatusAddsUpPerStatus() {
        Map<String, Decimal> totals = FoodDonationController.getKgByStatus();
        System.assert(totals.get('Pending') == 30, 'Pending total should be 30');
        System.assert(totals.get('Cancelled') == 5, 'Cancelled total should be 5');
    }
}
