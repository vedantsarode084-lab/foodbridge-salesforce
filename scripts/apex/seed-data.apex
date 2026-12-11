// Run in Developer Console > Debug > Open Execute Anonymous Apex
// or:  sf apex run --file scripts/apex/seed-data.apex
List<Food_Donation__c> donations = new List<Food_Donation__c>{
    new Food_Donation__c(Donor_Name__c = 'Fresh Mart Nagpur', Quantity_Kg__c = 15, Expiry_Date__c = Date.today().addDays(1)),
    new Food_Donation__c(Donor_Name__c = 'Daily Needs',       Quantity_Kg__c = 20, Expiry_Date__c = Date.today().addDays(2),
                         NGO_Name__c = 'Roti Foundation', Status__c = 'Confirmed'),
    new Food_Donation__c(Donor_Name__c = 'Bakery Plus',       Quantity_Kg__c = 9,  Expiry_Date__c = Date.today().addDays(3),
                         NGO_Name__c = 'Aahar Seva Trust', Status__c = 'In Transit'),
    new Food_Donation__c(Donor_Name__c = 'Fresh Mart Nagpur', Quantity_Kg__c = 25, Expiry_Date__c = Date.today().addDays(5))
};
insert donations;
System.debug('Inserted ' + donations.size() + ' donations');
