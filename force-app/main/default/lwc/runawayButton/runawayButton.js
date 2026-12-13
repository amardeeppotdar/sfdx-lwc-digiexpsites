import { LightningElement, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

export default class RunawayButton extends NavigationMixin(LightningElement) {

    /*
        Experience Builder Properties
        These can be configured from Experience Cloud Builder
    */
    @api buttonLabel = 'NO then Catch Me!';
    @api movementMode = 'Run Away';
    @api actionType = 'Show Alert';
    @api actionValue = 'Success!';
    @api successHoverText = 'You catched me!, Yes I\'m yours! 💘';

    /*
        Holds dynamic button label text
    */
    currentLabel;

    /*
        Initialize button label when component loads
    */
    connectedCallback() {
        this.currentLabel = this.buttonLabel;
    }

    /*
        Runaway Movement Logic
        Moves button randomly but keeps it inside visible screen
    */
    handleMove(event) {

        // Stop movement if admin selects "Stay Put"
        if (this.movementMode !== 'Run Away') {
            return;
        }

        /*
            IMPORTANT:
            Use currentTarget instead of Target
            currentTarget always refers to lightning-button element
        */
        const btn = event.currentTarget;

        /*
            Calculate safe screen boundaries
            Ensures button never moves outside visible viewport
        */
        const maxX = window.innerWidth - btn.offsetWidth - 50;
        const maxY = window.innerHeight - btn.offsetHeight - 50;

        /*
            Generate random coordinates inside visible screen
        */
        const newX = Math.floor(Math.random() * maxX);
        const newY = Math.floor(Math.random() * maxY);

        /*
            Use fixed positioning
            Allows button to move freely across entire screen
        */
        btn.style.position = 'fixed';
        btn.style.left = `${newX}px`;
        btn.style.top = `${newY}px`;
    }

    /*
        Change button text when user hovers
    */
    handleHoverText() {
        this.currentLabel = this.successHoverText;
    }

    /*
        Restore original text when hover ends
    */
    resetText() {
        this.currentLabel = this.buttonLabel;
    }

    /*
        Executes configured action when button is clicked
    */
    handleClick() {

        // Show browser alert
        if (this.actionType === 'Show Alert') {
            alert(this.actionValue);
        }

        // Navigate to external URL
        else if (this.actionType === 'Go to URL') {

            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: this.actionValue
                }
            });

        }
    }
}