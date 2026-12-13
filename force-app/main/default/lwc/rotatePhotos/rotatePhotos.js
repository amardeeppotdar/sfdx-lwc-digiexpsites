import { LightningElement, api, track } from 'lwc';

export default class RotatePhotos extends LightningElement {
    @api cmsImage1;
    @api cmsImage2;
    @api cmsImage3;
    @api cmsImage4;
    @api cmsImage5;
    @api cmsImage6;

    @track rotateX = 345;
    @track rotateY = 0;

    isDragging = false;
    startX = 0;
    startY = 0;

    handlePointerDown(event) {
        this.isDragging = true;
        this.startX = event.clientX;
        this.startY = event.clientY;
        event.preventDefault();
    }

    handlePointerMove(event) {
        // If the cursor is just hovering without clicking, exit immediately
        if (!this.isDragging) return;

        const deltaX = event.clientX - this.startX;
        const deltaY = event.clientY - this.startY;

        const sensitivity = 0.5;
        this.rotateY += deltaX * sensitivity;
        this.rotateX -= deltaY * sensitivity;
        this.startX = event.clientX;
        this.startY = event.clientY;
        event.preventDefault();
    }

    handlePointerUp() {
        this.isDragging = false;
    }

    // Crucial step: If the cursor leaves the div area, immediately kill the drag state
    handlePointerLeave() {
        this.isDragging = false;
    }

    get cubeStyle() {
        return `transform: rotateX(${this.rotateX}deg) rotateY(${this.rotateY}deg);`;
    }

    resolveUrl(val) {
        if (!val) return null;
        if (typeof val === 'object' && val.url) return val.url;
        return typeof val === 'string' ? `/sfsites/c/cms/delivery/media/${val}` : null;
    }
    resolveStyle(img, index, totalCount) {
        const calculatedAngle = (360 / totalCount) * (index + 1);

        return `
            background-image: url(${this.resolveUrl(img)});
            background-repeat: no-repeat;
            background-position: center;
            background-size: cover;
            transform: rotateY(${calculatedAngle}deg) translateZ(clamp(5rem, 40vw, 22rem));
        `;
    }
    get cards() {
        // Array of raw data
        const rawCards = [
            { id: 1, cls: 'card rc1', img: this.cmsImage1 },
            { id: 2, cls: 'card rc2', img: this.cmsImage2 },
            { id: 3, cls: 'card rc3', img: this.cmsImage3 },
            { id: 4, cls: 'card rc4', img: this.cmsImage4 },
            { id: 5, cls: 'card rc5', img: this.cmsImage5 },
            { id: 6, cls: 'card rc6', img: this.cmsImage6 }
        ];

        const totalCount = rawCards.length;

        // Map through them to attach the dynamic style
        return rawCards.map((card, index) => {
            return {
                id: card.id,
                cls: card.cls,
                style: this.resolveStyle(card.img, index, totalCount)
            };
        });
    }
}