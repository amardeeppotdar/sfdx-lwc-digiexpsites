import { LightningElement, track, api } from 'lwc';
import getVisitorCount from '@salesforce/apex/VisitorController.getVisitorCount';
export default class VisitorCount extends LightningElement {
    @track count = 0;
    @api recordId = '';
    connectedCallback() {
        this.fetchVisitorCount();
    }

    fetchVisitorCount() {
        getVisitorCount(
            { id: this.recordId }
        )
            .then(result => {
                this.count = result;
            })
            .catch(error => {
                console.error(error);
            });
    }
}