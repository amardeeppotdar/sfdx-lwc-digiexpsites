import { LightningElement, track } from 'lwc';

export default class ChocolateGiftSelector extends LightningElement {

    /* ======================================================
       ADMIN CONFIGURABLE CHOCOLATE DATA
       (Later can be moved to Custom Metadata / Custom Setting)
       ====================================================== */
    chocolates = [
        { id: 1, name: 'Dairy Milk', icon: '🍫', message: 'Ananya, You are sweeter than chocolate in my life ❤️' },
        { id: 2, name: 'Candy', icon: '🍡', message: 'Ananya, You are my golden treasure 💛' },
        { id: 3, name: 'Lolipop', icon: '🍭', message: 'Ananya, Life gives me sweet breaks because of you 💕' },
        { id: 4, name: 'Dark Chocolate', icon: '🤎', message: 'Ananya, Our love is Deep, strong and irresistible 🔥' }
    ];

    /* ======================================================
       Reactive UI Variables
       ====================================================== */

    // Selected romantic message
    @track selectedMessage = '';

    // Controls chocolate rain animation
    @track showRain = false;

    // Background gradient controller
    @track gradientIndex = 0;

    // Chocolate rain array generator
    rainItems = Array.from({ length: 20 }, (_, i) => i);

    /* ======================================================
       Gradient Background Themes
       ====================================================== */
    gradients = [
        'bg-one',
        'bg-two',
        'bg-three',
        'bg-four'
    ];

    /* ======================================================
       Dynamic Background Class
       ====================================================== */
    get backgroundClass() {
        return `background ${this.gradients[this.gradientIndex]}`;
    }

    /* ======================================================
       Handle Chocolate Selection
       ====================================================== */
    handleChocolateClick(event) {

        const selectedId = parseInt(event.currentTarget.dataset.id);

        // Find selected chocolate
        const selectedChocolate = this.chocolates.find(
            choc => choc.id === selectedId
        );

        // Display romantic message
        this.selectedMessage = selectedChocolate.message;

        // Trigger chocolate rain animation
        this.triggerRain();

        // Change gradient background
        this.changeGradient();
    }

    /* ======================================================
       Chocolate Rain Animation Controller
       ====================================================== */
    triggerRain() {
        this.showRain = true;

        // Stop rain after animation
        setTimeout(() => {
            this.showRain = false;
        }, 3000);
    }

    /* ======================================================
       Gradient Rotator
       ====================================================== */
    changeGradient() {
        this.gradientIndex =
            (this.gradientIndex + 1) % this.gradients.length;
    }
}