import { LightningElement, api, track } from 'lwc';
import { subscribe, unsubscribe, onError } from 'lightning/empApi';
export default class LiveDateTimeMessage extends LightningElement {

    // ===== Admin Properties =====
    @api cardTitle = '';
    @api showTime = false;
    @api showHearts = false;
    @api theme = 'romantic';

    @api defaultMessage = 'तुझ्या एका हसण्याने माझा पूर्ण दिवस \'सेट\' होतो... त्यामुळे आज दिवसभर हसत राहा, म्हणजे मला कमी ओरडा बसेल! शुभ सकाळ, अनन्या! ❤️';

    @api roseDayMessage =
        'अनन्या, या गुलाबाच्या पाकळ्यांसारखं आपलं प्रेमही बहरत राहो... फक्त गुलाबाला काटे असतात, तसे तू मला टोचत जाऊ नकोस म्हणजे झालं! \'रोझ डे\'च्या मनापासून शुभेच्छा!  🌹';

    @api chocolateDayMessage =
        'तुझा राग जितका कडू आहे, तितकंच तुझं प्रेम गोड आहे. हॅपी चॉकलेट डे, अनन्या! 🍫';

    @api proposeDayMessage =
        'अनन्या, माझ्या आयुष्याचा सिनेमा तुझ्याशिवाय अपूर्ण आहे. हॅपी प्रपोज डे, बायको! 💍';

    @api teddyDayMessage =
        'अनन्या, माझ्या आयुष्यातल्या सगळ्यात गोड टेडीला, टेडी डे च्या खूप खूप शुभेच्छा! 🧸';

    @api promiseDayMessage =
        'अनन्या, वचन देतो की सुखात आणि दु:खात तुझा हात कधीच सोडणार नाही. हॅपी प्रॉमिस डे! 🤝';

    @api hugDayMessage =
        'अनन्या, तुझी मिठी हे माझ्यासाठी जगातील सर्वात सुरक्षित ठिकाण आहे. जगातील सगळी टेन्शन पळून जातात. खरंच, तुझी मिठी म्हणजे माझ्यासाठी \'रिचार्ज\' पॉईंट आहे!  हॅपी हग डे! 🤗';
    @api kissDayMessage =
        'अनन्या, तुझ्या एका स्पर्शाने माझं सगळं जग उजळून निघतं. तू आहेस म्हणून प्रत्येक दिवस खास वाटतो. अशीच जादू कायम करत राहा. हॅपी किस डे, बायको! 💋';

    @api valentinesDayMessage =
        'अनन्या, जगात खूप साऱ्या प्रेमगाथा असतील, पण तुझी आणि माझी \'जोडी\' सर्वात भारी आहे. माझ्या आयुष्याला अर्थ दिल्याबद्दल आभार. हॅपी व्हॅलेंटाईन डे, बायको! ❤️';

    dayName;
    formattedDate;
    formattedTime;
    specialMessage;
    // Performance optimization: keep the clock timer lifecycle controlled and single-instance
    timer;
    randomTheme;

    @track title = 'Waiting for event...';
    @track message = 'Please publish an event.';
    subscription = {};
    connectedCallback() {
        this.registerErrorListener();
        this.handlesubscribe();
        if (this.timer) {
            return;
        }

        const themes = ['romantic', 'elegant', 'sunset', 'beauty'];
        this.randomTheme =
            themes[Math.floor(Math.random() * themes.length)];
        this.updateDateTime();
        this.timer = setInterval(() => {
            this.updateDateTime();
        }, 1000);
    }
    registerErrorListener() {
        onError((error) => {
            console.error('empApi error: ', JSON.stringify(error));
        });
    }

    handlesubscribe() {
        subscribe('/event/Notification__e', -1, (response) => {
            const tit = response.data.payload.Title__c;
            const msg = response.data.payload.Message__c;
            this.title = tit;
            this.message = msg;
            console.log('start subscribe - ' + this.title);
            console.log('message - ' + this.message);
        }).then((response) => {
            this.subscription = response;
            console.log('Successfully subscribed to: ', JSON.stringify(response.channel));
        });
        onError(error => {
            console.error('Streaming API error:', error);
        });
    }
    disconnectedCallback() {
        clearInterval(this.timer);
        if (this.subscription && this.subscription.id) {
            unsubscribe(this.subscription, (response) => {
                console.log('Unsubscribed successfully: ', JSON.stringify(response));
            });
        }
    }

    updateDateTime() {
        const now = new Date();
        const hour = now.getHours();

        this.dayName = now.toLocaleDateString('MR-IN', { weekday: 'long' });

        this.formattedDate = now.toLocaleDateString('MR-IN', {
            day: 'numeric',
            month: 'long',
            year: 'numeric'
        });

        // 1. Determine Marathi Period
        let period = "";
        if (hour >= 4 && hour < 6) {
            period = "पहाट \n🌄";
        }
        else if (hour >= 6 && hour < 12) {
            period = "सकाळ \n☀️";
        } else if (hour >= 12 && hour < 16) {
            period = "दुपार \n⛱️";
        } else if (hour >= 16 && hour < 19) {
            period = "सायं. \n🪔";
        } else if (hour >= 19 && hour < 21) {
            period = "संध्या. \n🌜";
        } else {
            period = "रात्रौ \n🌃";
        }

        // 2. Format time digits only (removes AM/PM/म.पू./म.नं.)
        const timeOptions = { hour : 'numeric', minute : '2-digit', second : '2-digit', hour12: true };
        const timeString = now.toLocaleTimeString('MR-IN', timeOptions)
            .replace(/[APMमपूांतं.]/g, '') // Strips any English or Marathi AM/PM characters
            .replace(/:/g, ' : ')          // Add spaces before and after each colon
            .trim();
        // 3. Combine them
        this.formattedTime = `भारतवर्ष ${timeString} ${period}`;

        this.setSpecialMessage(now);
    }

    setSpecialMessage(now) {
        const day = now.getDate();
        const month = now.getMonth() + 1;
        this.specialMessage = this.defaultMessage;
        if (month === 2) {
            if (day >= 7 && day <= 14) {
                this.cardTitle = '❤️ प्रेमाचा आठवडा ❤️';
            }
            else if (day <= 6) {
                this.cardTitle = "प्रेमाच्या दिवसाची प्रतीक्षा... ⏳";
            }
            else {
                this.cardTitle = 'हवेत प्रेम आहे की नाही माहीत नाही, पण घरात तुझं राज्य नक्कीच आहे! ❤️';
            }
        } else if (month === 3 && day === 9) {
            this.cardTitle = '🎉 \nलग्नाच्या वाढदिवसाच्या शुभेच्छा! \n🎉';
        } else if (month === 7 && day === 6) {
            this.cardTitle = '🎂 वाढदिवसाच्या शुभेच्छा अनन्या 🎂';
        } else {
            this.cardTitle = '❤️ तुझा आजचा दिवस एकदम भारी जावो, म्हणजे माझाही दिवस शांततेत जाईल! ❤️';  // reset for other months
        }

        if (month === 2) {
            if (day === 7) this.specialMessage = this.roseDayMessage;
            else if (day === 8) this.specialMessage = this.proposeDayMessage;
            else if (day === 9) this.specialMessage = this.chocolateDayMessage;
            else if (day === 10) this.specialMessage = this.teddyDayMessage;
            else if (day === 11) this.specialMessage = this.promiseDayMessage;
            else if (day === 12) this.specialMessage = this.hugDayMessage;
            else if (day === 13) this.specialMessage = this.kissDayMessage;
            else if (day === 14) this.specialMessage = this.valentinesDayMessage;
        }
        else if (month === 3 && day === 9) {
            this.specialMessage = 'अनन्या, माझ्यासारख्या साध्या माणसाला इतकी वर्ष सहन केलंस, तुला खरंच \'परमवीर चक्र\' मिळायला हवं! लग्नाच्या वाढदिवसाच्या शुभेच्छा! 🎉';
        }
        else if (month === 7 && day === 6) {
            this.specialMessage = 'अनन्या, वाढदिवसाच्या शुभेच्छा अनन्या! तू कितीही वर्षांची झालीस तरी माझ्यासाठी तु नेहमीच नवीन आहेस! 🎂';
        }
    }

    get cardClass() {
        return `card theme-${this.randomTheme}`;
    }
}