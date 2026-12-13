import { LightningElement, track } from 'lwc';

// Teddy image from public source (you can replace later)
import TEDDY from '@salesforce/resourceUrl/teddySleeping';
import STAR_TEXTURE from '@salesforce/resourceUrl/starTexture';

export default class DreamTeddy extends LightningElement {

    // Teddy static resource
    teddyImage = TEDDY;

    // Controls dream bubble visibility
    @track showDream = false;

    // Stores selected love message
    @track dreamMessage = '';

    // Romantic dream messages including Ananya
    messages = [
        "In my dreams, Ananya holds my hand and makes my world magical ❤️",
        "Every night my heart whispers only one name… Ananya 🌙",
        "I saw Ananya smiling in my dream… and I never wanted to wake up 💫",
        "My dream world feels complete when Ananya is beside me 🧸",
        "Even the stars in my dreams shine brighter when Ananya appears ✨",
        "I dreamed that Ananya hugged me… it felt warmer than reality 💖",
        "If dreams were forever, I would choose to stay with Ananya 💕",
        "My teddy heart beats only for Ananya in every dream 🌹"
    ];

    // Runs when teddy is clicked
    handleTeddyClick() {

        // Pick random message
        const randomIndex = Math.floor(Math.random() * this.messages.length);
        this.dreamMessage = this.messages[randomIndex];

        // Show dream bubble
        this.showDream = true;
    }

    get starStyle() {
    return `background-image:url(${STAR_TEXTURE})`;
}

}