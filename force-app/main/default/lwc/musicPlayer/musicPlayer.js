import { LightningElement, api } from 'lwc';

export default class MusicPlayer extends LightningElement {
    @api theme = 'romantic';
    connectedCallback() {
        const themes = ['romantic','elegant','sunset','beauty'];
        this.randomTheme =
            themes[Math.floor(Math.random() * themes.length)];
    }
    get cardClass() {
        return `card theme-${this.randomTheme}`;
    }
}