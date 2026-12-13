import { LightningElement, track } from 'lwc';

export default class TeddyBuilder extends LightningElement {

    /* ===============================
       STATE VARIABLES
    ================================ */

    @track teddyColor = '#8B5A2B';
    @track eyeStyle = 'normal';
    @track accessory = 'none';
    @track showTeddy = false;

    /* ===============================
       DROPDOWN OPTIONS
    ================================ */

    colorOptions = [
        { label: 'Classic Brown', value: '#8B5A2B' },
        { label: 'Pink', value: '#ff9ecb' },
        { label: 'Yellow', value: '#efb445' },
        { label: 'Blue', value: '#87ceeb' },
        { label: 'Lavender', value: '#c8a2c8' }
    ];

    eyeOptions = [
        { label: 'Normal', value: 'normal' },
        { label: 'Cute', value: 'cute' },
        { label: 'Blinking', value: 'blink' }
    ];

    accessoryOptions = [
        { label: 'None', value: 'none' },
        { label: 'Bow 🎀', value: 'bow' },
        { label: 'Heart ❤️', value: 'heart' },
        { label: 'Star ⭐', value: 'star' }
    ];

    /* ===============================
       EVENT HANDLERS
    ================================ */

    handleColorChange(event){
        this.teddyColor = event.detail.value;
    }

    handleEyeChange(event){
        this.eyeStyle = event.detail.value;
    }

    handleAccessoryChange(event){
        this.accessory = event.detail.value;
    }

    generateTeddy(){
        this.showTeddy = true;
    }

    /* ===============================
       GETTERS
    ================================ */

    get teddyStyle(){
        return `background:${this.teddyColor}`;
    }

    get eyeClass(){
        return `eyes ${this.eyeStyle}`;
    }

    get showBow(){
        return this.accessory === 'bow';
    }

    get showHeart(){
        return this.accessory === 'heart';
    }

    get showStar(){
        return this.accessory === 'star';
    }
}