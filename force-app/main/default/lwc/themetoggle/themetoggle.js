import { LightningElement } from 'lwc';

export default class ThemeToggle extends LightningElement {
    handleToggle(event) {
        const isDark = event.target.checked;
        if (isDark) {
            document.body.classList.add('night-theme');
        } else {
            document.body.classList.remove('night-theme');
        }
    }
}