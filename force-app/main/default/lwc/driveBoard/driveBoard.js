import { LightningElement, api, wire, track } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { subscribe, unsubscribe, MessageContext } from 'lightning/messageService';
import DRIVE_FILTER_CHANNEL from '@salesforce/messageChannel/DriveFilterChannel__c';
import getEligibleStudents from '@salesforce/apex/DriveBoardController.getEligibleStudents';
import shortlistStudents from '@salesforce/apex/DriveBoardController.shortlistStudents';

export default class DriveBoard extends LightningElement {
    @api recordId;

    @track selectedIds = [];
    programmeFilter = 'ALL';
    minCgpaFilter = 0;

    allStudents = [];
    wiredStudentsResult;
    error;
    isLoading = true;
    subscription = null;

    @wire(MessageContext)
    messageContext;

    @wire(getEligibleStudents, { driveId: '$recordId' })
    wiredStudents(result) {
        this.wiredStudentsResult = result;
        this.isLoading = false;
        if (result.data) {
            this.allStudents = result.data;
            this.error = undefined;
        } else if (result.error) {
            this.error = result.error;
            this.allStudents = [];
        }
    }

    connectedCallback() {
        this.subscribeToFilterChannel();
    }

    disconnectedCallback() {
        if (this.subscription) {
            unsubscribe(this.subscription);
            this.subscription = null;
        }
    }

    subscribeToFilterChannel() {
        if (!this.subscription) {
            this.subscription = subscribe(
                this.messageContext,
                DRIVE_FILTER_CHANNEL,
                (message) => this.handleFilterMessage(message)
            );
        }
    }

    handleFilterMessage(message) {
        this.programmeFilter = message.programme || 'ALL';
        this.minCgpaFilter = message.minCgpa ? Number(message.minCgpa) : 0;
    }

    get filteredStudents() {
        return this.allStudents
            .filter((s) => {
                const matchesProg =
                    this.programmeFilter === 'ALL' ||
                    (s.programme && s.programme.toLowerCase().includes(this.programmeFilter.toLowerCase()));
                const matchesCgpa = Number(s.cgpa ?? 0) >= this.minCgpaFilter;
                return matchesProg && matchesCgpa;
            })
            .map((s) => ({
                ...s,
                isSelected: this.selectedIds.includes(s.id)
            }));
    }

    get showEmptyState() {
        return !this.isLoading && !this.error && this.filteredStudents.length === 0;
    }

    get shortlistButtonLabel() {
        return this.selectedIds.length > 0
            ? `Shortlist selected (${this.selectedIds.length})`
            : 'Shortlist selected';
    }

    get isShortlistDisabled() {
        return this.selectedIds.length === 0 || this.isLoading;
    }

    handleShortlistToggle(event) {
        const { studentId, selected } = event.detail;
        if (selected && !this.selectedIds.includes(studentId)) {
            this.selectedIds = [...this.selectedIds, studentId];
        } else if (!selected) {
            this.selectedIds = this.selectedIds.filter((id) => id !== studentId);
        }
    }

    async handleShortlistSelected() {
        if (!this.selectedIds.length) {
            return;
        }
        this.isLoading = true;
        try {
            const count = await shortlistStudents({
                driveId: this.recordId,
                studentIds: this.selectedIds
            });
            this.selectedIds = [];
            await refreshApex(this.wiredStudentsResult);
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: `${count} student(s) shortlisted for this drive.`,
                    variant: 'success'
                })
            );
        } catch (err) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error shortlisting students',
                    message: err?.body?.message || 'An unexpected error occurred.',
                    variant: 'error'
                })
            );
        } finally {
            this.isLoading = false;
        }
    }
}
