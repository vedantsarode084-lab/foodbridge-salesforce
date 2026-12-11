/**
 * Apex controller used by the foodDonationList Lightning Web Component.
 * WITH USER_MODE makes the query respect the current user's object/field permissions.
 */
public with sharing class FoodDonationController {

    @AuraEnabled(cacheable=true)
    public static List<Food_Donation__c> getDonations(String status) {
        if (String.isBlank(status) || status == 'All') {
            return [
                SELECT Id, Name, Donor_Name__c, NGO_Name__c, Quantity_Kg__c, Expiry_Date__c, Status__c
                FROM Food_Donation__c
                WITH USER_MODE
                ORDER BY Expiry_Date__c ASC
                LIMIT 100
            ];
        }
        return [
            SELECT Id, Name, Donor_Name__c, NGO_Name__c, Quantity_Kg__c, Expiry_Date__c, Status__c
            FROM Food_Donation__c
            WHERE Status__c = :status
            WITH USER_MODE
            ORDER BY Expiry_Date__c ASC
            LIMIT 100
        ];
    }

    /** Total kilograms per status (aggregate query) - handy for a dashboard or chart. */
    @AuraEnabled(cacheable=true)
    public static Map<String, Decimal> getKgByStatus() {
        Map<String, Decimal> result = new Map<String, Decimal>();
        for (AggregateResult ar : [
            SELECT Status__c s, SUM(Quantity_Kg__c) total
            FROM Food_Donation__c
            WITH USER_MODE
            GROUP BY Status__c
        ]) {
            result.put((String) ar.get('s'), (Decimal) ar.get('total'));
        }
        return result;
    }
}
