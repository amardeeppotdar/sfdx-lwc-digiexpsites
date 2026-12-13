import { LightningElement, api } from 'lwc';

export default class TextOnImage extends LightningElement {

    @api cmsImage;
    @api imageUrl;
    @api staticResource;
    @api subtitle;
    @api fontColor;
    // Existing
    @api textAlign = 'center';   // left | center | right
    @api textSize = '16';

    // 🔥 NEW (position control)
    @api verticalAlign = 'center'; // top | center | bottom
    @api horizontalAlign = 'center'; // left | center | right

    // 🔥 NEW (box control)
    @api boxWidth = '100';   // %
    @api boxPadding = '10';  // px

    // Class
    get computedTextClass() {
        return `overlay-text h-${this.horizontalAlign} v-${this.verticalAlign}`;
    }

    // Style
    get computedTextStyle() {
        return `
        font-size:${this.textSize}px;
        text-align:${this.textAlign};
        width:${this.boxWidth}%;
        padding:${this.boxPadding}px;
        color:${this.fontColor};
    `;
    }

    // NEW PROPERTIES FOR EFFECTS
    @api fade;
    @api zoom;
    @api rotate;
    @api flip;
    @api blur;
    @api grayscale;
    @api sepia;
    @api bright;
    @api contrast;
    @api skew;
    @api rotateX;
}