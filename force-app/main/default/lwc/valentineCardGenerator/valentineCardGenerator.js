import { LightningElement, track } from 'lwc';
import stickersRes from '@salesforce/resourceUrl/valentineStickers';

export default class ValentineCardGenerator extends LightningElement {
    @track toName = '';
    @track fromName = '';
    @track message = '';
    @track selectedStickers = [];

    gradients = [
        { id: 1, style: 'background:linear-gradient(45deg,#ff758c,#ff7eb3);', colors: ['#ff758c','#ff7eb3'], dark:false },
        { id: 2, style: 'background:linear-gradient(45deg,#667eea,#764ba2);', colors: ['#667eea','#764ba2'], dark:true },
        { id: 3, style: 'background:linear-gradient(45deg,#f6d365,#fda085);', colors: ['#f6d365','#fda085'], dark:false },
        { id: 4, style: 'background:linear-gradient(45deg,#43cea2,#185a9d);', colors: ['#43cea2','#185a9d'], dark:true },
        { id: 5, style: 'background:linear-gradient(45deg,#ff9a9e,#fad0c4);', colors: ['#ff9a9e','#fad0c4'], dark:false }
    ];

    selectedGradient = this.gradients[0];
    fontColor = '#222';

    stickers = [
        { name: 'kiss1', url: stickersRes + '/kiss1.png' },
        { name: 'kiss2', url: stickersRes + '/kiss2.png' },
        { name: 'kiss3', url: stickersRes + '/kiss3.png' },
        { name: 'kiss4', url: stickersRes + '/kiss4.png' },
        { name: 'kiss5', url: stickersRes + '/kiss5.png' },
        { name: 'kiss6', url: stickersRes + '/kiss6.png' },
        { name: 'kiss7', url: stickersRes + '/kiss7.png' },
        { name: 'kiss8', url: stickersRes + '/kiss8.png' },
        { name: 'kiss9', url: stickersRes + '/kiss9.png' },
        { name: 'kiss10', url: stickersRes + '/kiss10.png' }
    ];

    handleTo(e){ this.toName = e.target.value; this.renderCard(); }
    handleFrom(e){ this.fromName = e.target.value; this.renderCard(); }
    handleMessage(e){
        let input = e.target.value;
        if (input.length > 200) input = input.substring(0,200); // safeguard
        this.message = input;
        this.renderCard();
    }

    selectGradient(e){
        const id = e.target.dataset.id;
        const selected = this.gradients.find(g => g.id == id);
        this.selectedGradient = selected;
        this.fontColor = selected.dark ? '#fff' : '#222';
        this.renderCard();
    }

    // Restrict max stickers to 3
    addSticker(e){
        if(this.selectedStickers.length < 3){
            this.selectedStickers = [...this.selectedStickers, e.target.src];
            this.renderCard();
        } else {
            alert('You can only add up to 3 stickers.');
        }
    }

    renderedCallback() {
        this.renderCard();
    }

    // Helper: wrap text automatically
    wrapText(ctx, text, x, y, maxWidth, lineHeight) {
        const words = text.split(' ');
        let line = '';
        for (let n = 0; n < words.length; n++) {
            const testLine = line + words[n] + ' ';
            const metrics = ctx.measureText(testLine);
            const testWidth = metrics.width;
            if (testWidth > maxWidth && n > 0) {
                ctx.fillText(line, x, y);
                line = words[n] + ' ';
                y += lineHeight;
            } else {
                line = testLine;
            }
        }
        ctx.fillText(line, x, y);
    }

    renderCard() {
        const canvas = this.template.querySelector('.card-canvas');
        if (!canvas) return;
        const ctx = canvas.getContext('2d');

        // Clear canvas
        ctx.clearRect(0, 0, canvas.width, canvas.height);

        // Gradient background
        const gradient = ctx.createLinearGradient(0,0,canvas.width,canvas.height);
        this.selectedGradient.colors.forEach((c,i) => gradient.addColorStop(i, c));
        ctx.fillStyle = gradient;
        ctx.fillRect(0,0,canvas.width,canvas.height);

        // Text styling
        ctx.fillStyle = this.fontColor;
        ctx.textAlign = 'center';

        ctx.font = 'bold 36px "Brush Script MT", "Comic Sans MS", cursive';
        ctx.fillText(`To: ${this.toName}`, canvas.width/2, 60);

        // Centered wrapped message
        ctx.font = 'bold 40px "Brush Script MT", "Comic Sans MS", cursive';
        this.wrapText(ctx, this.message, canvas.width/2, canvas.height/2, canvas.width - 80, 50);

        ctx.font = 'bold 36px "Brush Script MT", "Comic Sans MS", cursive';
        ctx.fillText(`From: ${this.fromName}`, canvas.width/2, canvas.height - 60);

        // Stickers (size: 150x150, max 3, centered horizontally)
        const stickerSize = 150;
        const gap = 20;
        const totalWidth = this.selectedStickers.length * stickerSize + (this.selectedStickers.length - 1) * gap;
        let startX = (canvas.width - totalWidth) / 2; // center alignment
        const y = 100;

        this.selectedStickers.forEach((src, idx) => {
            const img = new Image();
            img.crossOrigin = 'anonymous';
            img.src = src;
            img.onload = () => {
                ctx.drawImage(img, startX + idx * (stickerSize + gap), y, stickerSize, stickerSize);
            };
        });
        //Remove stricker when click on it
        
       canvas.onclick = (e) => {
            const rect = e.target.getBoundingClientRect();
            const touch = e.touches ? e.touches[0] : e;

            // 1. Get the raw CSS coordinates
            const cssX = touch.clientX - rect.left;
            const cssY = touch.clientY - rect.top;

            // 2. Scale coordinates to match internal Canvas resolution
            // This solves the "drifting" and "outside click" issue
            const clickX = cssX * (e.target.width / rect.width);
            const clickY = cssY * (e.target.height / rect.height);

            const tolerance = 15; // "Fat finger" buffer

            for (let i = this.selectedStickers.length - 1; i >= 0; i--) {
                // Double check: Are these EXACTLY the same values used in renderCard()?
                const stickerX = startX + i * (stickerSize + gap);
                const stickerY = y;

                if (
                    clickX >= stickerX - tolerance &&
                    clickX <= stickerX + stickerSize + tolerance &&
                    clickY >= stickerY - tolerance &&
                    clickY <= stickerY + stickerSize + tolerance
                ) {
                    this.selectedStickers.splice(i, 1);
                    this.renderCard();
                    break; 
                }
            }
        };
    }

    // High-quality PNG export
    downloadImage() {
        const canvas = this.template.querySelector('.card-canvas');
        const link = document.createElement('a');
        link.href = canvas.toDataURL('image/png', 1.0); // max quality
        link.download = 'ValentineCard.png';
        link.click();
    }
    clearMessage() {
        this.toName = '';
        this.fromName = '';
        this.message = '';
        this.renderCard();
    }
}