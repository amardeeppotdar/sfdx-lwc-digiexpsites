import { LightningElement, api } from 'lwc';

export default class TextDisplayCustom extends LightningElement {
    @api heading = 'Valentine Message to Ananya!';
    @api displayText = 'कॉलेजची टॉपर तू, आणि मी तुझ्या सोबतीने पुढे चाललो 😎 \nतुझ्या साथीनं आयुष्याचा प्रत्येक पेपर पास झालो ❤️ \nकधी रागात शिकवतेस, कधी प्रेमाने सावरतेस 🌸 \nमाझ्या आयुष्याची दिशा तूच — तुझ्यामुळेच मी पूर्ण झालो 😄, \nI Love You. अनन्या! हॅपी व्हॅलेंटाईन डे.';
    @api textSize = '';
    @api textColor = '#ffffff';
    @api backgroundColor = 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)';
    @api borderRadius = '16px';
    @api padding = '10px 40px';

    get formattedMessage() {
        return this.displayText.replace(/\n/g, '<br/>');
    }

    get textSizeClass() {
        return this.textSize || '20px';
    }

    get containerStyle() {
        return `background: ${this.backgroundColor}; border-radius: ${this.borderRadius}; padding: ${this.padding};`;
    }

    get headingStyle() {
        return `font-size: 30px; color: ${this.textColor};`;
    }

    get textStyle() {
        return `font-size: ${this.textSizeClass}; color: ${this.textColor};`;
    }
}