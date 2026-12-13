import { LightningElement, api } from 'lwc';

export default class MagicScrollProposal extends LightningElement {

    /* ===============================
       Scroll State
    =============================== */
    isScrollOpen = false;
    displayedText = '';

    /* ===============================
       Configurable Properties
    =============================== */

    @api messageText =
        'To,\nMy Love Ananya, \nIn the pages of destiny, our story was written long ago... Will you paint your life with me? ❤️';

    @api fontSize = '30px';

    typingSpeed = 60;
    readingDelay = 5000;
    typingInterval;


    /* ===============================
       Handle Whitespace + New Lines
    =============================== */
    get formattedMessage() {

        if (!this.messageText) return '';

        // Convert \n to real newline
        let text = this.messageText.replace(/\\n/g, '<br/>');

        // Preserve spaces & formatting
        // Inject justify styling inside rich text
        return `<div style="text-align: justify;">${text}</div>`;
            return text;
        }


    /* ===============================
       Scroll Open
    =============================== */
    openScroll() {

        if (this.isScrollOpen) return;

        this.isScrollOpen = true;
        this.startTypingEffect();
    }


    /* ===============================
       Dynamic Scroll Class
    =============================== */
    get scrollClass() {
        return this.isScrollOpen
            ? 'scroll-wrapper open'
            : 'scroll-wrapper';
    }


    /* ===============================
       Dynamic Font Style
    =============================== */
    get typingStyle() {
        return `font-size:${this.fontSize}; white-space: pre-line;`;
    }


    /* ===============================
       Typing Animation
    =============================== */
    startTypingEffect() {

        let text = this.formattedMessage;
        let index = 0;

        clearInterval(this.typingInterval);

        this.typingInterval = setInterval(() => {

            this.displayedText =
                text.substring(0, index + 1);

            index++;

            if (index === text.length) {
                clearInterval(this.typingInterval);
                this.autoCloseScroll();
            }

        }, this.typingSpeed);
    }


    /* ===============================
       Auto Close Scroll
    =============================== */
    autoCloseScroll() {

        setTimeout(() => {

            this.isScrollOpen = false;

            setTimeout(() => {
                this.displayedText = '';
            }, 600);

        }, this.readingDelay);
    }
}