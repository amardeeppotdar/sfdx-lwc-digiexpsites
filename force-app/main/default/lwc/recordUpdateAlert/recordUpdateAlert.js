import { LightningElement, api } from 'lwc';
import { notifyRecordUpdateAvailable } from 'lightning/uiRecordApi';
import { subscribe, unsubscribe, onError } from "lightning/empApi";

export default class RecordUpdateAlert extends LightningElement {
    @api recordId;
    isVisible = false;
    @api channelName;
    subscription = {};

    connectedCallback() {
        this.handleSubscribe();
        this.registerErrorListener();
    }

    disconnectedCallback() {
        this.handleUnsubscribe();
    }

    handleSubscribe() {
        const messageCallback = (response) => {
            try {
                console.log("New message received at "+ new Date().toISOString());
                this.handleResponse(response);
            } catch (error) {
                console.error("Error inside LWC messageCallback: ", error?.message || error);
            }
        };

        subscribe(this.channelName, -1, messageCallback)
            .then((response) => {
                console.log("Subscription request sent to: ", JSON.stringify(response.channel));
                this.subscription = response;
            })
            .catch((error) => {
                console.error("Subscription failed: ", error);
            });
    }

    handleUnsubscribe() {
        if (this.subscription && Object.keys(this.subscription).length > 0) {
            unsubscribe(this.subscription, (response) => {
                console.log("unsubscribe() response: ", JSON.stringify(response));
                this.subscription = {};
                this.isVisible = false;
            });
        }
    }

    registerErrorListener() {
        onError((error) => {
            console.log("Received error from server: ", JSON.stringify(error));
        });
    }

    handleResponse(response) {
        // 1. Fixed casing: Support 'ChangeEventHeader' (Capital C)
        const recordIds = response?.data?.payload?.ChangeEventHeader?.recordIds
            || response?.data?.payload?.changeEventHeader?.recordIds;

        if (!this.recordId || !Array.isArray(recordIds)) {
            return;
        }

        // 2. Safe 15/18-character ID comparison
        const currentRecordId = String(this.recordId).toUpperCase();
        const recordIdExists = recordIds.some((id) => {
            return id && currentRecordId.startsWith(String(id).toUpperCase());
        });

        if (recordIdExists) {
            this.isVisible = true; // Component will now show
        }
    }

    async handleRefresh() {
        await notifyRecordUpdateAvailable([{ recordId: this.recordId }]);
        this.isVisible = false;
    }
}