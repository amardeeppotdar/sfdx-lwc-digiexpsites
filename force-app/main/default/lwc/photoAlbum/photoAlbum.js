import { LightningElement, api, track } from 'lwc';

export default class PhotoAlbum extends LightningElement {
    @api cmsImage1; @api cmsImage2; @api cmsImage3; @api cmsImage4; @api cmsImage5;
    @api text1; @api text2; @api text3; @api text4; @api text5;
    @api title;

    @track currentIndex = 0;
    @track displayedImage; // The image actually shown on the left
    autoFlipInterval;

    resolveUrl(val) {
        if (!val) return null;
        if (typeof val === 'object' && val.url) return val.url;
        return typeof val === 'string' ? `/sfsites/c/cms/delivery/media/${val}` : null;
    }

    get imageList() {
        return [
            this.resolveUrl(this.cmsImage1),
            this.resolveUrl(this.cmsImage2),
            this.resolveUrl(this.cmsImage3),
            this.resolveUrl(this.cmsImage4),
            this.resolveUrl(this.cmsImage5)
        ].filter(url => url !== null);
    }

    // Add this logic inside your textList getter
    get textList() {
        const texts = [this.text1, this.text2, this.text3, this.text4, this.text5];
        const total = this.imageList.length;

        return texts.slice(0, total).map((txt, index) => {
            let zIndex = total - index;
            if (index === this.currentIndex) zIndex = total + 1;

            return {
                content: txt,
                id: `page-${index}`,
                className: index < this.currentIndex ? 'leaf flipped' : 'leaf',
                style: `z-index: ${zIndex};`,
                // NEW: The back of the current leaf shows the NEXT image
                // When index 0 flips, its back shows Image 1 (the 2nd image)
                backImage: this.imageList[index + 1] ? this.imageList[index + 1] : this.imageList[0]
            };
        });
    }

    connectedCallback() {
        // Set initial image
        this.displayedImage = this.imageList[0];
        this.startAutoFlip();
    }

    disconnectedCallback() {
        clearInterval(this.autoFlipInterval);
    }

    startAutoFlip() {
        this.autoFlipInterval = setInterval(() => {
            if (this.currentIndex < this.imageList.length - 1) {
                this.currentIndex++;

                // DELAY logic: Wait 800ms (half of 1.6s flip) before swapping the left image
                setTimeout(() => {
                    this.displayedImage = this.imageList[this.currentIndex];
                }, 800);

            } else {
                // Reset to start
                setTimeout(() => {
                    this.currentIndex = 0;
                    this.displayedImage = this.imageList[0];
                }, 3000);
            }
        }, 5000);
    }
}