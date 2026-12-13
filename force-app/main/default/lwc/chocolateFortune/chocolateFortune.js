import { LightningElement, track } from 'lwc';

export default class ChocolateFortune extends LightningElement {

    /* ===========================================
       Reactive Variables
       =========================================== */

    // Stores fortune message displayed to user
    @track fortuneMessage = '';

    // Controls chocolate break animation
    @track isBroken = false;

    // Controls which gradient background is applied
    @track backgroundIndex = 0;

    /* ===========================================
       Fortune Messages Collection
       Easy to maintain and extend
       =========================================== */
    fortunes = [
        '🍫 Ananya, Your love will grow sweeter every day',
        '❤️ Ananya, I\'m thinking about you right now',
        '🌹 Ananya, A surprise romantic moment is coming soon',
        '💖 Ananya, Your bond will become stronger this year',
        '✨ Ananya, Love will find you in unexpected ways',
        '😍 Ananya, A beautiful memory is waiting to be created',
        '💕 Ananya, Your hearts are perfectly aligned',
        '🌟 Ananya, Happiness in love is around the corner'
    ];

    /* ===========================================
       Gradient Background Class Collection
       Each index maps to CSS gradient style
       =========================================== */
    gradients = [
        'bg-one',
        'bg-two',
        'bg-three',
        'bg-four',
        'bg-five'
    ];

    /* ===========================================
       Dynamic Chocolate Class Getter
       Applies "broken" animation class
       =========================================== */
    get chocolateClass() {
        return this.isBroken ? 'chocolate broken' : 'chocolate';
    }

    /* ===========================================
       Dynamic Background Class Getter
       Changes gradient every break
       =========================================== */
    get backgroundClass() {
        return `background ${this.gradients[this.backgroundIndex]}`;
    }

    /* ===========================================
       Main Logic - Break Chocolate
       =========================================== */
    breakChocolate() {

        /* ---- Generate Random Fortune ---- */
        const randomIndex = Math.floor(Math.random() * this.fortunes.length);
        this.fortuneMessage = this.fortunes[randomIndex];

        /* ---- Trigger Break Animation ---- */
        this.isBroken = true;

        /* ---- Change Background Gradient ---- */
        this.changeBackground();

        /* ---- Reset Chocolate After Animation ---- */
        setTimeout(() => {
            this.isBroken = false;
        }, 1500);
    }

    /* ===========================================
       Background Gradient Rotator
       Moves to next gradient in list
       =========================================== */
    changeBackground() {
        this.backgroundIndex = (this.backgroundIndex + 1) % this.gradients.length;
    }
}