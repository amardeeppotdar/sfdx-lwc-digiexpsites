import { LightningElement, wire, api } from 'lwc';
import { subscribe, unsubscribe, onError } from 'lightning/empApi';
import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';
import { getFieldValue, getRecord, updateRecord, notifyRecordUpdateAvailable } from 'lightning/uiRecordApi';
import CASE_STATUS_FIELD from '@salesforce/schema/Case.Status';
import CASE_ID from '@salesforce/schema/Case.Id';
import CASE_OBJECT from '@salesforce/schema/Case';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
export default class CaseProgressIndicator extends LightningElement {
    currentStatus;
    statusOptions;
    @api recordId;
    @api statusFieldApiName = CASE_STATUS_FIELD.fieldApiName;

    @wire(getObjectInfo, { objectApiName: CASE_OBJECT })
    objectInfo;

    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: CASE_STATUS_FIELD
    })
    picklistfunction({ error, data }) {
        if (data) {
            this.statusOptions = data.values;
        } else if (error) {
            console.error('Error fetching picklist values:', error);
        }
    }

    @wire(getRecord, { recordId: "$recordId", fields: [CASE_STATUS_FIELD] })
    getRecordOutput({ data, error }) {
        if (data) {
            this.currentStatus = getFieldValue(data, CASE_STATUS_FIELD);
        } else if (error) {
            console.error('Error fetching case record:', error);
        }
    }

    channelName = "/event/Case_Detail__e";
    subscription = {};

    connectedCallback() {
        this.handleSubscribe();
        this.registerErrorListener();
    }

    disconnectedCallback() {
        this.handleUnsubscribe();
    }

    handleSubscribe() {
        // Callback invoked whenever a new event message is received
        const messageCallback = (response) => {
            console.log("New message received: ", JSON.stringify(response));
            this.handleEventMessage(response);
        };

        // Invoke subscribe method of empApi. Pass reference to messageCallback
        subscribe(this.channelName, -1, messageCallback).then((response) => {
            // Response contains the subscription information on subscribe call
            console.log("Subscription request sent to: ", JSON.stringify(response.channel));
            this.subscription = response;
        });
    }

    registerErrorListener() {
        // Invoke onError empApi method
        onError((error) => {
            console.log("Received error from server: ", JSON.stringify(error));
            // Error contains the server-side error
        });
    }
    handleUnsubscribe() {
        this.toggleSubscribeButton(false);

        // Invoke unsubscribe method of empApi
        unsubscribe(this.subscription, (response) => {
            console.log("unsubscribe() response: ", JSON.stringify(response));
            // Response is true for successful unsubscribe
        });
    }
    async handleEventMessage(response) {
        console.log("Received event message: ", JSON.parse(JSON.stringify(response)));
        if (response.hasOwnProperty('data') && response.data.hasOwnProperty('payload')) {
            const payload = response.data.payload;
            const fields = {};
            fields[CASE_STATUS_FIELD.fieldApiName] = payload.Case_Status__c;
            fields[CASE_ID.fieldApiName] = payload.Case_Id__c;
            await updateRecord({ fields });
            await notifyRecordUpdateAvailable([{ recordId: this.recordId }]);
            const evt = new ShowToastEvent({
                title: "SUCCESS",
                message: `Case status updated to ${payload.Case_Status__c}`,
                variant: 'success'
            });
            this.dispatchEvent(evt);
        }
    }
}