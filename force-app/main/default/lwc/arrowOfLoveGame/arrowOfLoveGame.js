import { LightningElement, track } from 'lwc';

export default class ArrowOfLoveGame extends LightningElement {

    /* ============================================================
       GAME STATE VARIABLES
    ============================================================ */

    @track arrowFlying = false;
    @track heartHit = false;
    @track showProposal = false;
    @track proposalMessage = '';

    score = 0;
    attempts = 0;


    /* ============================================================
       RANDOM ROMANTIC MESSAGES
       One message shown per successful hit
    ============================================================ */
    proposalMessages = [

        '💘 You pierced my heart… Will you stay there forever?',
        '❤️ Cupid guided you perfectly… Will you love me?',
        '💍 That shot felt like destiny… I love you. Will you?',
        '✨ You hit love perfectly… Let\'s write our forever story.',
        '🌹 My heart chose you… Will you accept it?',
        '💖 Every arrow leads me to you.',
        '🥰 You aimed at my heart and won my soul.',
        '🌟 That shot changed my universe… Be mine forever?',
        '💞 You didn\'t miss… just like I never miss loving you.',
        '💓 Your love hits deeper every time.'
    ];


    /* ============================================================
       Computed CSS Class for Arrow
    ============================================================ */
    get arrowClass() {
        return `arrow ${this.arrowFlying ? 'fly' : ''}`;
    }


    /* ============================================================
       Computed CSS Class for Heart Explosion
    ============================================================ */
    get heartClass() {
        return `heart ${this.heartHit ? 'explode' : ''}`;
    }


    /* ============================================================
       MAIN GAME LOGIC
       Triggered when user shoots arrow
    ============================================================ */
    shootArrow() {

        /* Prevent multiple clicks during animation */
        if (this.arrowFlying) return;

        this.attempts++;

        /* -------------------------------------------
           Hide old proposal when user tries again
        ------------------------------------------- */
        this.showProposal = false;

        this.arrowFlying = true;

        /* Random hit logic */
        const hit = Math.random() > 0.5;

        setTimeout(() => {

            if (hit) {

                this.score++;

                /* Reset explosion so animation replays */
                this.heartHit = false;

                setTimeout(() => {
                    this.heartHit = true;
                }, 50);


                /* -------------------------------------------
                   Pick RANDOM proposal message
                ------------------------------------------- */
                const randomIndex =
                    Math.floor(Math.random() * this.proposalMessages.length);

                this.proposalMessage =
                    this.proposalMessages[randomIndex];

                this.showProposal = true;
            }

            this.arrowFlying = false;

        }, 1200);
    }

}