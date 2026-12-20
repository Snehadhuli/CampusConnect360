import { LightningElement, api } from 'lwc';

export default class StudentCard extends LightningElement {
    @api student;
    @api selected = false;

    get isChecked() {
        return this.student?.isShortlisted || this.selected;
    }

    get formattedCgpa() {
        const val = Number(this.student?.cgpa ?? 0);
        return val.toFixed(2);
    }

    get badgeClass() {
        const cgpa = Number(this.student?.cgpa ?? 0);
        if (cgpa >= 8) {
            return 'cgpa-badge cgpa-green';
        }
        if (cgpa >= 6.5) {
            return 'cgpa-badge cgpa-amber';
        }
        return 'cgpa-badge cgpa-grey';
    }

    handleToggle(event) {
        this.dispatchEvent(
            new CustomEvent('shortlisttoggle', {
                detail: {
                    studentId: this.student.id,
                    selected: event.target.checked
                }
            })
        );
    }
}
