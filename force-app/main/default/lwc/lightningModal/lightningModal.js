import { LightningElement, api, track } from 'lwc';
import { loadStyle } from 'lightning/platformResourceLoader';
import XP_CSS from '@salesforce/resourceUrl/XP_CSS';
import loveyou from '@salesforce/resourceUrl/loveyou';
import sadlove from '@salesforce/resourceUrl/sadlove';

export default class LightningModal extends LightningElement {
    @api buttonLabel = 'Open Application';
    @api demoResultFontSize;
    @api showResult;

    // Deprecated - No longer used in this demo, but kept for backward compatibility
    @api yesString;
    @api buttonVariant;
    @api modalSize;
    @api modalBody;
    @api modalHeader;

    @track showFirstScreen;
    @track showSecondScreen;
    @track showResult = false;
    @track showLoading = false;
    @track showSticker = false;

    demoResult = 'unset';
    statictext = 'C:\\Users\\GuestUser> start AnanyaLoveResponse_x64.exe\n';
    fontColor = '#000000';
    titleBarText;
    stickerUrl = '';
    lastSelection = 0;

    // Timer references
    _typingTimer;
    _stickerTimer;
    _resetTimer;
    _initialTimer;
    xpCssLink;
    isCssLoaded = false;

    renderedCallback() {
        if (this.isCssLoaded) return;
        loadStyle(this, XP_CSS)
            .then(() => {
                this.isCssLoaded = true;
                this.xpCssLink = document.querySelector(`link[href="${XP_CSS}"]`);
            })
            .catch(error => console.error('Error loading XP.css', error));
    }

    // Clear all timers when component is destroyed
    disconnectedCallback() {
        this.clearAllTimers();
        this.removeXpCss();
    }

    removeXpCss() {
        if (this.xpCssLink && this.xpCssLink.parentNode) {
            this.xpCssLink.parentNode.removeChild(this.xpCssLink);
        }
        this.xpCssLink = null;
        this.isCssLoaded = false;
    }

    clearAllTimers() {
        clearTimeout(this._initialTimer);
        clearTimeout(this._stickerTimer);
        clearTimeout(this._resetTimer);
        clearInterval(this._typingTimer);
    }

    get winstyle() {
        const base = `position: relative; display: flex; flex-direction: ${this.lastSelection === 0 ? 'column' : 'column-reverse'};`;
        return this.lastSelection === 0
            ? `${base} display: block !important; scroll-behavior: none; vertical-align: middle;`
            : `${base} background: #000 !important; height: 350px; scroll-behavior: smooth;`;
    }

    get computedTextStyle() {
        if (this.lastSelection === 0) {
            return `color: black !important; font-family: 'Dancing Script', cursive !important; font-size: 60px !important; text-align: center !important; font-weight: 800 !important; display: block;`;
        }
        return `color: ${this.fontColor} !important; font-size: ${this.demoResultFontSize} !important; text-align: justify !important; font-weight: 500 !important; display: flex; flex-direction: column; justify-content: flex-end;`;
    }

    get cursorStyle() {
        return this.lastSelection === 0 ? `color: transparent !important; animation: none !important; display: none !important;` : ``;
    }

    handleQuestion() {
        this.showResult = false;
        this.showLoading = true;
        this._initialTimer = setTimeout(() => this.firstScreen(), 6000);
    }

    firstScreen() {
        this.showLoading = false;
        this.titleBarText = '💌 Ananya Love Response';
        this.demoResult = 'Ananya,\nDo you love me?';
        this.showFirstScreen = true;
        this.showSecondScreen = false;
        this.statictext = '';
        this.stickerUrl = '';
        this.showResult = true;
    }

    handleLove() { this.processSelection(1); }
    handleDontLove() { this.processSelection(2); }

    processSelection(selection) {
        this.lastSelection = selection;
        this.showFirstScreen = false;
        this.showSecondScreen = true;
        this.handleDemoModal(selection);
    }

    async handleDemoModal(selection) {
        this.titleBarText = '📟 Terminal v2.O - ASP Guest Mode';
        const time = new Date().toTimeString().split(' ')[0];
        this.showResult = true;
        this.statictext = 'C:\\Users\\GuestUser> start AnanyaLoveResponse_x64.exe\n';

        if (selection === 1) {
            this.fontColor = '#0f0';
            this.demoResult = time +
                ' | SUCCESS | System.RelationshipUpdate: I am beyond lucky ' +
                'to have fallen in love with my best friend. I ❤️ You Ananya. \n' +
                'DEPLOYMENT STATUS: COMPLETED SUCCESSFULLY ❤️\n' +
                '\nTRANSACTION DETAILS: \n' +
                '- Record Type: Eternal_Partnership_v2.0\n' +
                '- Relationship: Master-Detail (Integrity: 100%)\n' +
                '- Selection: "I Love You" – Validated & Committed to Database.\n' +
                '\nSYSTEM LOGS: \n' +
                time + ' | Processing Feelings... [OK]\n' +
                time + ' | Validating Smile... [OK]\n' +
                time + ' | Happiness Levels... [OVERFLOW LOVE - TOO HIGH]\n' +
                '\nNEXT STEPS: \n' +
                'This session will remain active forever for Ananya. Please continue your love for the husband ' +
                'to maintain 99.9% uptime of hugs and happiness.\n' +
                'For any issues, please contact your husband Mr. Aarav immediately for more love and support. ❤️\n' +
                '***END OF LOGS***';
        } else {
            this.fontColor = '#FF0000';
            this.demoResult = time + ' | USER_DEBUG | | FATAL_ERROR | \n' +
                'System.DmlException: Relationship Type: Master-Detail \n' +
                'FIELD_VALIDATION_EXCEPTION: [Selection: "I don\'t love you"] \n' +
                '\nERROR DETAILS: \n' +
                '[Error Code: 143 – Marriage Deployed Successfully ❤️] \n' +
                '- Logic Violation: Selected value is physically impossible in this life. Child record exists.\n' +
                '- Conflict Detected: AnanyaHeart.dll has encountered a "NullPointerException" regarding this claim.\n' +
                '- System Status: Deployment of "Sadness" rolled back successfully. ❤️\n' +
                '\nADVICE: \n' +
                'Choice rejected by Global Validation Rule. Please contact your husband Mr. Aarav for an ' +
                'emergency session of more hugs, kisses, and "I love you too" re-initialization.\n' +
                '***END OF LOGS***';
        }
        this.startTypingEffect();
    }

    startTypingEffect() {
        const text = this.demoResult;
        let index = 0;
        this.demoResult = '';
        clearInterval(this._typingTimer);
        this._typingTimer = setInterval(() => {
            if (index < text.length) {
                this.demoResult = text.substring(0, ++index);
            } else {
                clearInterval(this._typingTimer);
            }
        }, 30);
    }

    handleOK() {
        clearInterval(this._typingTimer);
        this.titleBarText = '💌 Ananya Love Response';
        this.demoResult = '';
        this.statictext = '';
        this.stickerUrl = this.lastSelection === 1 ? loveyou : sadlove;
        this.showSticker = true;

        this._stickerTimer = setTimeout(() => {
            this.showSticker = false;
            this.statictext = 'C:\\Users\\GuestUser> ';
        }, 4000);

        this._resetTimer = setTimeout(() => this.handleClose(), 5000);
    }

    handleReset() {
        this.clearAllTimers();
        this.showSticker = false;
        this.stickerUrl = '';
        this.lastSelection = 0;
        this.firstScreen();
    }

    handleClose() {
        this.clearAllTimers();
        this.showResult = this.showFirstScreen = this.showSecondScreen = this.showSticker = false;
        this.demoResult = 'unset';
        this.lastSelection = 0;
        this.statictext = this.stickerUrl = '';
    }
}