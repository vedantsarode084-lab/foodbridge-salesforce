import { LightningElement, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getDonations from '@salesforce/apex/FoodDonationController.getDonations';

import DONOR from '@salesforce/schema/Food_Donation__c.Donor_Name__c';
import NGO from '@salesforce/schema/Food_Donation__c.NGO_Name__c';
import QUANTITY from '@salesforce/schema/Food_Donation__c.Quantity_Kg__c';
import EXPIRY from '@salesforce/schema/Food_Donation__c.Expiry_Date__c';
import STATUS from '@salesforce/schema/Food_Donation__c.Status__c';

const COLUMNS = [
    { label: 'Number', fieldName: 'Name' },
    { label: 'Donor', fieldName: 'Donor_Name__c' },
    { label: 'NGO', fieldName: 'NGO_Name__c' },
    { label: 'Quantity (kg)', fieldName: 'Quantity_Kg__c', type: 'number' },
    { label: 'Expiry', fieldName: 'Expiry_Date__c', type: 'date-local' },
    { label: 'Status', fieldName: 'Status__c' }
];

export default class FoodDonationList extends LightningElement {
    columns = COLUMNS;
    formFields = [DONOR, NGO, QUANTITY, EXPIRY, STATUS];
    statusFilter = 'All';
    showForm = false;
    rows = [];
    errorMessage;
    wiredResult; // kept so we can refresh after creating a record

    statusOptions = [
        { label: 'All', value: 'All' },
        { label: 'Pending', value: 'Pending' },
        { label: 'Confirmed', value: 'Confirmed' },
        { label: 'In Transit', value: 'In Transit' },
        { label: 'Delivered', value: 'Delivered' },
        { label: 'Cancelled', value: 'Cancelled' }
    ];

    // '$statusFilter' makes the wire re-run whenever the filter changes
    @wire(getDonations, { status: '$statusFilter' })
    wiredDonations(result) {
        this.wiredResult = result;
        const { data, error } = result;
        if (data) {
            this.rows = data;
            this.errorMessage = undefined;
        } else if (error) {
            this.rows = [];
            this.errorMessage = error.body ? error.body.message : 'Something went wrong';
        }
    }

    get hasRows() {
        return this.rows && this.rows.length > 0;
    }

    get toggleLabel() {
        return this.showForm ? 'Close' : 'New Donation';
    }

    handleStatusChange(event) {
        this.statusFilter = event.detail.value;
    }

    toggleForm() {
        this.showForm = !this.showForm;
    }

    async handleCreated() {
        this.dispatchEvent(
            new ShowToastEvent({ title: 'Success', message: 'Donation created', variant: 'success' })
        );
        this.showForm = false;
        await refreshApex(this.wiredResult);
    }
}
