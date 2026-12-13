import { LightningElement, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

// ✅ Fix 1: Properly extend NavigationMixin
export default class ImageCustom extends NavigationMixin(LightningElement) {

    @api cmsImage;
    @api imageUrl;
    @api staticResource;
    @api title;
    @api subtitle;
    @api textAlign = 'center';
    @api textSize = '22';
    @api sitePage;

    // Effects
    @api fade; @api zoom; @api rotate; @api flip; @api blur; 
    @api grayscale; @api sepia; @api bright; @api contrast; 
    @api skew; @api rotateX;

    interval;
    imgElement;

    get finalImage() {
        if (this.cmsImage) {
            if (typeof this.cmsImage === 'object' && this.cmsImage.url) return this.cmsImage.url;
            if (typeof this.cmsImage === 'string') return `/sfsites/c/cms/delivery/media/${this.cmsImage}`;
        }
        // ✅ Fix 2: Better static resource pathing for sites
        return this.imageUrl || (this.staticResource ? `/sfsites/c/resource/${this.staticResource}` : null);
    }

    get computedTextStyle() { 
        return `
            text-align:${this.textAlign};
            font-size:${this.textSize}px;
        `; 
    }

    get selectedEffects() {
        const effects = [];
        const props = ['fade', 'zoom', 'rotate', 'flip', 'blur', 'grayscale', 'sepia', 'bright', 'contrast', 'skew', 'rotateX'];
        props.forEach(prop => { if (this[prop]) effects.push(prop); });
        return effects;
    }

    handleImageClick() {
        if (!this.sitePage) {
            return;
        }

        // Extract page name - handle both string and object values
        let pageName = this.sitePage;
        
        if (typeof this.sitePage === 'object') {
            pageName = this.sitePage.value || this.sitePage.name || this.sitePage;
        }

        console.log('🔗 Attempting navigation:');
        console.log('   Page Name:', pageName);
        console.log('   Page Name Type:', typeof pageName);
        console.log('   Raw sitePage value:', this.sitePage);
        console.log('   Current URL:', window.location.href);

        try {
            console.log('📡 Calling NavigationMixin.Navigate with comm__namedPage');
            const navigationState = {
                type: 'comm__namedPage',
                attributes: { name: pageName }
            };
            console.log('   Navigation payload:', JSON.stringify(navigationState));
            
            this[NavigationMixin.Navigate](navigationState);
            console.log('✅ Navigation initiated');
        } catch (error) {
            console.error('❌ Navigation failed:', error);
            alert('Navigation error: ' + error.message);
        }
    }

    renderedCallback() {
        // ✅ Fix 3: Ensure interval starts only once and element exists
        if (this.interval) return; 

        this.imgElement = this.template.querySelector(".main-image");
        if (this.imgElement) {
            this.startEffectLoop();
        }
    }

    startEffectLoop() {
        const effects = this.selectedEffects;
        if (effects.length === 0) return;

        this.interval = setInterval(() => {
            const randomIndex = Math.floor(Math.random() * effects.length);
            const effect = effects[randomIndex];

            this.imgElement.className = "main-image";
            void this.imgElement.offsetWidth; // Force repaint
            this.imgElement.classList.add(effect);
        }, 2000);
    }

    disconnectedCallback() {
        if (this.interval) clearInterval(this.interval);
    }
}