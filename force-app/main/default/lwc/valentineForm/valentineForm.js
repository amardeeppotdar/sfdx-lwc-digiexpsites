import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class MyEntryForm extends LightningElement {

    // Configurable font sizes
    @api titleFontPx = 24;
    @api labelFontPx = 20;

    specialMessage = '';
    successMessage = '';

    // Store name temporarily for validation logic
    enteredName = '';

    connectedCallback() {
        this.specialMessage = this.getTodaySpecialMessage();
    }

    renderedCallback() {
        const cardHeading = this.template.querySelector('.custom-heading');
        if (cardHeading) {
            cardHeading.style.setProperty('--title-font-size', `${this.titleFontPx}px`);
        }

        const labels = this.template.querySelectorAll('.custom-label');
        labels.forEach(lbl => {
            lbl.style.setProperty('--label-font-size', `${this.labelFontPx}px`);
        });
    }

    // ============================
    // Capture Name During Submit
    // ============================
    handleSubmit(event) {
        // Prevent default form submit
        event.preventDefault();

        // Get field values from form
        const fields = event.detail.fields;

        // Store Name value for later success message logic
        this.enteredName = fields.Name || '';

        // Submit form manually
        this.template
            .querySelector('lightning-record-edit-form')
            .submit(fields);
    }

    // ============================
    // Handle Successful Save
    // ============================
    handleSuccess(event) {
        // Convert name to lowercase for case-insensitive comparison
        const nameLower = this.enteredName.toLowerCase();

        // Funny message logic
        if (!nameLower.includes('ananya')) {

            // Funny message if name is not Ananya
            this.successMessage =
                '😄 You are not my wife, Application received, but wife position already filled!';
        } else {

            // Romantic message if name contains Ananya
            this.successMessage =
                '💖 Welcome my love Ananya! Message saved successfully!';
        }

        // Toast notification
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success 🎉',
                message: 'Love responce saved successfully!',
                variant: 'success'
            })
        );

        // Reset all input fields after save
        const inputFields =
            this.template.querySelectorAll('lightning-input-field');

        inputFields.forEach(field => {
            field.reset();
        });
    }

    // ============================
    // Valentine Week Messages
    // ============================
    getTodaySpecialMessage() {

        const today = new Date();
        const month = today.getMonth() + 1;
        const day = today.getDate();

        const weekMap = {
            7: `🌹 Today is Rose Day — express love with roses!`,
            8: `💍 Today is Propose Day — share your feelings!`,
            9: `🍫 Today is Chocolate Day — share sweetness!`,
            10: `🧸 Today is Teddy Day — show care & comfort!`,
            11: `🤝 Today is Promise Day — build trust and commitment!`,
            12: `🤗 Today is Hug Day — spread warmth and love!`,
            13: `💋 Today is Kiss Day — cherish affection!`,
            14: `❤️ Today is Valentine’s Day — celebrate love!`
        };

        return (month === 2 && weekMap[day])
            ? weekMap[day]
            : `💌 Celebrate love every day!`;
    }
}