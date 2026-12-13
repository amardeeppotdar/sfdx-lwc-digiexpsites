import { LightningElement, api } from 'lwc';
export default class SiteTitle extends LightningElement {
    @api cmsImage;
    @api imageUrl;
    @api staticResource;
    @api siteTitle;
    hideName = false;
    hideThanks = true;
    thanksTimer;
    disconnectedCallback() {
        clearTimeout(this.thanksTimer);
    }
    get loveSealSrc() {
        if (this.cmsImage) {
            if (typeof this.cmsImage === 'object' && this.cmsImage.url) return this.cmsImage.url;
            if (typeof this.cmsImage === 'string') return `/sfsites/c/cms/delivery/media/${this.cmsImage}`;
        }
        // ✅ Fix 2: Better static resource pathing for sites
        return this.imageUrl || (this.staticResource ? `/sfsites/c/resource/${this.staticResource}` : null);
    }
    handleClick() {
        this.hideName = true;
        this.hideThanks = false;
        this.thanksTimer = setTimeout(() => {
            this.hideName = false;
            this.hideThanks = true;
        }, 3000);

    }
}