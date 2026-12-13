import { LightningElement, track } from 'lwc';
import fetchShlok from '@salesforce/apex/IntegrationController.callIntegration';

export default class Geeta extends LightningElement {
    @track chapter = 1;
    @track shlok = 1;
    @track result;
    maxShloks = {
        1: 48, 2: 73, 3: 44, 4: 43, 5: 30, 6: 48, 7: 31, 8: 29, 9: 35,
        10: 43, 11: 56, 12: 21, 13: 35, 14: 28, 15: 21, 16: 25, 17: 29, 18: 79
    };

    handleChapterChange(event) {
        this.chapter = String(event.target.value);
        this.validateInputs();
    }
    handleShlokChange(event) {
        this.shlok = String(event.target.value);
        this.validateInputs();
    }

    validateInputs() {
        if (!this.chapter || !this.shlok) {
            this.errorMessage = 'कृपया धडा (Chapter) आणि श्लोक (Shlok) क्रमांक प्रविष्ट करा!';
            this.result = null; // Clear any previous result on invalid input
            return;
        }

        const currentChapter = parseInt(this.chapter, 10);
        const currentShlok = parseInt(this.shlok, 10);

        if (currentChapter < 1 || currentChapter > 18) {
            this.errorMessage = `चुकीचा धडा क्रमांक! कृपया १ ते १८ मधील संख्या टाका.`;
            this.result = null; // Clear any previous result on invalid input
            return;
        }

        if (currentShlok < 1 || currentShlok > this.maxShloks[currentChapter]) {
            this.errorMessage = `अध्याय ${currentChapter} मध्ये फक्त ${this.maxShloks[currentChapter]} श्लोक आहेत! कृपया योग्य क्रमांक टाका.`;
            this.result = null; // Clear any previous result on invalid input
            return;
        }

        this.errorMessage = ''; // Clear any previous error messages
        return true;
    }
    // Getter that restructures individual JSON profile blocks into a clean serial list for LWC
    get formattedTranslations() {
        if (!this.result) return [];
        const marathiAuthorConfig = [
            { key: 'tej', marathiName: 'स्वामी तेजोमयानंद' },
            { key: 'siva', marathiName: 'स्वामी शिवानंद' },
            { key: 'purohit', marathiName: 'श्री पुरोहित स्वामी' },
            { key: 'chinmay', marathiName: 'स्वामी चिन्मयानंद' },
            { key: 'san', marathiName: 'डॉ. एस. संकरनारायण' },
            { key: 'adi', marathiName: 'स्वामी आदिदेवनंद' },
            { key: 'gambir', marathiName: 'स्वामी गंबीरानंद' },
            { key: 'madhav', marathiName: 'श्री माधवाचार्य' },
            { key: 'anand', marathiName: 'श्री आनंदगिरी' },
            { key: 'rams', marathiName: 'स्वामी रामसुखदास' },
            { key: 'raman', marathiName: 'श्री रामानुज' },
            { key: 'abhinav', marathiName: 'श्री अभिनव गुप्ता' },
            { key: 'sankar', marathiName: 'श्री शंकराचार्य' },
            { key: 'jaya', marathiName: 'श्री जयतीर्थ' },
            { key: 'vallabh', marathiName: 'श्री वल्लभाचार्य' },
            { key: 'ms', marathiName: 'श्री मधुसूदन सरस्वती' },
            { key: 'srid', marathiName: 'श्री श्रीधर स्वामी' },
            { key: 'dhan', marathiName: 'श्री धनपती' },
            { key: 'venkat', marathiName: 'वेदांतदेशिकाचार्य वेंकटनाथ' },
            { key: 'puru', marathiName: 'श्री पुरुषोत्तमजी' },
            { key: 'neel', marathiName: 'श्री नीलकंठ' },
            { key: 'prabhu', marathiName: 'अभयचरणारविन्द भक्तिवेदान्तस्वामी प्रभुपाद' }
        ];
        const orderedList = [];
        let displayCounter = 1;

        marathiAuthorConfig.forEach(config => {
            if (this.result[config.key] && this.result[config.key].author) {
                const item = this.result[config.key];

                orderedList.push({
                    key: config.key,
                    displayIndex: displayCounter++,
                    author: config.marathiName,
                    // Map common variations across your payload structures
                    hindiTranslation: item.ht || item.hc || null,
                    englishTranslation: item.et || null,
                    commentary: item.ec || item.sc || null
                });
            }
        });
        return orderedList;
    }
    handlePrev() {
        let currentChapter = parseInt(this.chapter, 10);
        let currentShlok = parseInt(this.shlok, 10);

        if (currentShlok > 1) {
            this.shlok = String(currentShlok - 1);
        } else if (currentChapter > 1) {
            this.chapter = String(currentChapter - 1);
            this.shlok = String(this.maxShloks[currentChapter - 1]);
        } else {
            this.errorMessage = 'आपण पहिल्या श्लोकावर आहात! कृपया शेवटचा अध्याय सुरू करा.';
            this.chapter = '18';
            this.shlok = String(this.maxShloks[18]);
        }
        this.handleCallout();
    }
    handleNext() {
        let currentChapter = parseInt(this.chapter, 10);
        let currentShlok = parseInt(this.shlok, 10);

        if (currentShlok < this.maxShloks[currentChapter]) {
            this.shlok = String(currentShlok + 1);
        } else if (currentChapter < Object.keys(this.maxShloks).length) {
            this.chapter = String(currentChapter + 1);
            this.shlok = '1';
        } else {
            this.errorMessage = 'आपण शेवटच्या श्लोकावर आहात! कृपया पुन्हा पहिला अध्याय सुरू करा.';
            this.chapter = '1';
            this.shlok = '1';
        }
        this.handleCallout();
    }

    handleCallout() {
        if (!this.validateInputs()) {
            return;
        }
        fetchShlok({
            configName: 'getgeeta',
            body: '',
            inputRecords: [],
            inputEndpoint: {
                'chapter': String(this.chapter),
                'shlok': String(this.shlok)
            }
        })
            .then(data => {
                this.result = JSON.parse(data);
            })
            .catch(err => {
                console.error('Callout fails:', err);
            });
    }
}