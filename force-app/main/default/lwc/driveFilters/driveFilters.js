import { LightningElement, wire } from 'lwc';
import { publish, MessageContext } from 'lightning/messageService';
import DRIVE_FILTER_CHANNEL from '@salesforce/messageChannel/DriveFilterChannel__c';

export default class DriveFilters extends LightningElement {
    selectedProgramme = 'ALL';
    minCgpa = 0;

    programmeOptions = [
        { label: 'All Programmes', value: 'ALL' },
        { label: 'B.Tech CSE', value: 'B.Tech CSE' },
        { label: 'B.Tech IT', value: 'B.Tech IT' },
        { label: 'B.Tech ECE', value: 'B.Tech ECE' },
        { label: 'MBA', value: 'MBA' }
    ];

    @wire(MessageContext)
    messageContext;

    handleProgrammeChange(event) {
        this.selectedProgramme = event.detail.value;
    }

    handleCgpaChange(event) {
        this.minCgpa = event.detail.value ? Number(event.detail.value) : 0;
    }

    publishFilters() {
        publish(this.messageContext, DRIVE_FILTER_CHANNEL, {
            programme: this.selectedProgramme,
            minCgpa: this.minCgpa
        });
    }

    resetFilters() {
        this.selectedProgramme = 'ALL';
        this.minCgpa = 0;
        this.publishFilters();
    }
}
