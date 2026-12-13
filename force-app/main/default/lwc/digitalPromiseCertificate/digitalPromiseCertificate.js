/*
=====================================================
 Romantic Certificate Generator
 LWR + Guest Safe
 PDF uses Helvetica Font (Salesforce Safe)
 Preview keeps Signtelly Font
=====================================================
*/

import { LightningElement, track, wire } from 'lwc';
import { createRecord } from 'lightning/uiRecordApi';
import LOVE_PROMISE_CERTIFICATE_OBJECT from '@salesforce/schema/Love_Promise_Certificate__c';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import NAME_FIELD from '@salesforce/schema/Love_Promise_Certificate__c.Name';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { loadScript } from 'lightning/platformResourceLoader';
import { SIGNTELLY_BASE64 } from './fontData';

/* Static Resources */
import jsPDFLib from '@salesforce/resourceUrl/jsPDF';
import sealImg from '@salesforce/resourceUrl/loveSeal';

export default class DigitalPromiseCertificate extends LightningElement {

    jsLoaded = false;
    @track certificateTo = '';
    @track certificateFrom = '';
    @track selectedPromise = '';
    @track mobileNumber = '';
    @track recordId;
    
    @wire(getRecord, {
        recordId: '$recordId',
        fields: [NAME_FIELD]
    })
    certificateRecord;
    dialogMessage = '';
    promiseOptions = [
        { label: 'Love you forever ❤️', value: 'I promise to love you in all your forms, Through all of life\'s sunshine and storms. No matter where our journey leads us to, My heart will always beat just for you.' },
        { label: 'Always support you 🤝', value: 'I promise, I will always support you, protect you, care about you and love you. You are the special person with whom I want to spend my life.' },
        { label: 'I am always here for you 💑', value: 'I promise to be your strength when you feel weak, And your joy when you feel sad. No matter what happens, I will never leave your side.' }
    ];

    get isPreviewHidden() {
        return (
            this.certificateTo &&
            this.certificateFrom &&
            this.selectedPromise &&
            this.mobileNumber
        );
    }

    renderedCallback() {
        if (this.jsLoaded) return;
        loadScript(this, jsPDFLib)
            .then(() => {
                this.jsLoaded = true;
                console.log('jsPDF Library Ready');
            })
            .catch(error => {
                console.error('Loading Error', error);
            });
    }

    get nameValue() {
        return getFieldValue(this.certificateRecord.data, NAME_FIELD);
    }

    handleToChange(event) { this.certificateTo = event.target.value; }
    handleFromChange(event) { this.certificateFrom = event.target.value; }
    handlePromiseChange(event) { this.selectedPromise = event.detail.value; }
    handleMobileChange(event) { this.mobileNumber = event.target.value; }
    showAlert(message) {
        this.dialogMessage = message;
        const dialog = this.template.querySelector('.alertDialog');
        dialog.showModal();
    }

    closeDialog() {
        this.template.querySelector('.alertDialog').close();
    }
    async handleSubmit() {
        if (!this.certificateTo || !this.certificateFrom || !this.selectedPromise) {
            this.showAlert('Please fill all fields');
            return;
        }
        if (!this.mobileNumber || this.mobileNumber.length !== 10 || !/^\d+$/.test(this.mobileNumber)) {
            this.showAlert('Please enter your valid 10-digit mobile number');
            return;
        }
        const fields = {
            Certificate_To__c: this.certificateTo,
            Certificate_From__c: this.certificateFrom,
            Promise__c: this.selectedPromise,
            Mobile_Number__c: this.mobileNumber
        };
        const recordInput = { apiName: LOVE_PROMISE_CERTIFICATE_OBJECT.objectApiName, fields };
        try {
            const record = await createRecord(recordInput);
            this.recordId = record.id; // ✅ set after creation
            this.showAlert('Certificate created successfully with Id: ' + record.id);
            this.dispatchEvent(new ShowToastEvent({
                title: 'Success',
                message: 'Certificate created with Id: ' + record.id,
                variant: 'success'
            }));
            await this.generateCertificate();
        } catch (error) {
            console.error(error);
        }
    }

    loadImageCompressed(url, quality = 0.5) {
        return new Promise((resolve, reject) => {
            const img = new Image();
            img.crossOrigin = 'Anonymous';
            img.onload = () => {
                const canvas = document.createElement('canvas');
                canvas.width = img.width;
                canvas.height = img.height;
                canvas.getContext('2d').drawImage(img, 0, 0);
                resolve(canvas.toDataURL('image/jpeg', quality));
            };
            img.onerror = reject;
            img.src = url;
        });
    }

    async generateCertificate() {
        const jsPDF = window.jspdf?.jsPDF || window.jsPDF;
        const doc = new jsPDF({ orientation: 'landscape', compress: true });
        doc.setTextColor(38, 20, 15);

        doc.addFileToVFS('Signtelly.ttf', SIGNTELLY_BASE64);
        doc.addFont('Signtelly.ttf', 'Signtelly', 'normal');

        const seal = await this.loadImageCompressed(sealImg, 0.8);
        const pageWidth = doc.internal.pageSize.getWidth();
        const pageHeight = doc.internal.pageSize.getHeight();

        doc.setDrawColor(212, 175, 55);
        doc.setLineWidth(3);
        doc.rect(8, 8, pageWidth - 16, pageHeight - 16);
        doc.setLineWidth(1);
        doc.rect(12, 12, pageWidth - 24, pageHeight - 24);

        doc.setFont('Signtelly', 'normal');
        doc.setFontSize(42);
        doc.text('Love Promise Certificate', pageWidth / 2, 45, { align: 'center' });

        doc.setFont('times', 'italic');
        doc.setFontSize(18);
        doc.text('This certificate is proudly presented to', pageWidth / 2, 70, { align: 'center' });

        doc.setFont('Signtelly', 'normal');
        doc.setFontSize(28);
        doc.text(this.certificateTo, pageWidth / 2, 90, { align: 'center' });

        doc.setFont('times', 'italic');
        doc.setFontSize(18);
        doc.text(this.selectedPromise, pageWidth / 2, 120, { align: 'center', maxWidth: 220 });

        let now = new Date();
        let parts = now.toString().split(" ");
        let dateLine = parts.slice(0, 4).join(" ");
        let timeLine = parts.slice(4).join(" ");

        doc.setFontSize(14);
        doc.line(40, pageHeight - 55, 122, pageHeight - 55);
        doc.text('Date: ' + dateLine +
            '\n\nCertificate Number: ' + this.nameValue
            , 40, pageHeight - 40);

        doc.line(pageWidth - 122, pageHeight - 55, pageWidth - 25, pageHeight - 55);
        doc.text(
            'Digitally Signed by \n' + this.certificateFrom +
            //'\nMobile : ' + this.mobileNumber +
            '\nDated on ' + dateLine +
            '\nTime: ' + timeLine,
            pageWidth - 122,
            pageHeight - 47
        );

        doc.addImage(seal, 'PNG', pageWidth / 2 - 20, pageHeight - 60, 40, 40);

        doc.setFontSize(8);
        doc.text('© Aarav Mehta Valentine Site 2026 . All rights reserved.', pageWidth / 2, pageHeight - 2, { align: 'center' });

        doc.save('Love_Promise_Certificate.pdf');
    }

    clearFields() {
        this.certificateTo = '';
        this.certificateFrom = '';
        this.selectedPromise = '';
        this.mobileNumber = '';
    }
}