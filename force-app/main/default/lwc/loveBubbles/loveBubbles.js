import { LightningElement, api, track } from 'lwc';

export default class LoveBubbles extends LightningElement {
    @api isVisible;
    @api bubbleText;
    @track clickedBubbles = [];
    eventBubbleText = null;
    bubbleColor = '#ffffff';
    bubbleFontWeight = '700';
    counter = 0;

    // 1. Listen to the entire window when component starts
    connectedCallback() {
        this.globalClickHandler = this.handleAddBubble.bind(this);
        window.addEventListener('click', this.globalClickHandler);
        this.bubbleListener =
            this.handleBubbleChange.bind(this);

        window.addEventListener(
            'changebubbletext',
            this.bubbleListener
        );
    }

    // 2. Stop listening if the component is removed (good practice)
    disconnectedCallback() {
        window.removeEventListener('click', this.globalClickHandler);
        window.removeEventListener(
            'changebubbletext',
            this.bubbleListener
        );
    }
    handleBubbleChange(event) {
        this.eventBubbleText =
            event.detail.text;
        this.bubbleColor =
            event.detail.color;
        this.bubbleFontWeight =
            event.detail.fontWeight;
    }
    get combinedClasses() {
        return `hearts ${this.isVisible ? 'slds-show' : 'slds-hide'}`;
    }

    renderedCallback() {
        const spans = this.template.querySelectorAll('.hearts span');
        spans.forEach(span => {
            span.style.setProperty('--my-content', `"${this.bubbleText}"`);
        });
    }

    handleAddBubble(event) {
        this.counter++;

        // Use clientX/Y to get the exact pixel on the screen
        const x = event.clientX;
        const y = event.clientY;
        const currentText =
            this.eventBubbleText ||
            this.bubbleText;
        const newBubble = {
            id: this.counter,
            // Position fixed ensures it stays exactly where you clicked
            text: currentText,
            style: `
                    position: fixed; 
                    left: ${x}px; 
                    top: ${y}px; 
                    pointer-events: none; 
                    z-index: 9999;
                    color:${this.bubbleColor};
                    font-weight:${this.bubbleFontWeight};
                `
        };

        this.clickedBubbles = [...this.clickedBubbles, newBubble];
        
        /* RESET TO DEFAULT */
        this.eventBubbleText = null;
        // Remove bubble after 1.5 seconds to keep the screen clean
        setTimeout(() => {
            this.clickedBubbles = this.clickedBubbles.filter(b => b.id !== newBubble.id);
        }, 1500);
    }
}