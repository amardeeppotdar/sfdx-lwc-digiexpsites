import { LightningElement, track } from 'lwc';

export default class TouchCounter extends LightningElement {
    currentCounter = 0;
    @track counter = 0;
    @track maalCount = 0;
    @track beads = [];

    connectedCallback() {
        this.generateBeads();
    }

    handleTouch() {
        this.counter++;
        this.currentCounter++;
        this.maalCount = Math.trunc(this.counter / 108);
        // Vibration Alert
        if ('vibrate' in navigator) {
            if (this.counter % 108 === 0) {
                navigator.vibrate([150, 70, 150]);
            } else {
                navigator.vibrate(50);
            }
        }

        // Update beads highlight
        this.generateBeads();
        window.dispatchEvent(
            new CustomEvent(
                'changebubbletext',
                {
                    detail: {
                        text: '॥ राम ॥',
                        color: '#dd7507 !important',
                        fontWeight: '900 !important'
                    }
                }
            )
        );
    }

    handleReset() {
        this.counter = 0;
        this.currentCounter = 0;
        this.maalCount = 0;
        this.generateBeads();
    }

    generateBeads() {
        this.beads = [];
        const total = 108;
        const radiusX = 150;
        const radiusY = 145;

        const centerX = 170;
        const centerY = 170;

        for (let i = 0; i < total; i++) {
            const angle =
                (((2 * Math.PI) / total) * i) + 7.8;
            const x =
                centerX +
                radiusX * Math.cos(angle);
            const y =
                centerY +
                radiusY * Math.sin(angle);
            this.beads.push({
                id: 'bead-' + i,
                className:
                    i < (this.counter % 108)
                        ? 'bead active'
                        : 'bead faded',
                style:
                    `left:${x}px;
                 top:${y}px;`
            });
        }
    }
}