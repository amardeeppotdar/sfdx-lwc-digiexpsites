public class TwilioWhatsAppQueueable implements Queueable, Database.AllowsCallouts {

    private List<Valentine__c> records;

    public TwilioWhatsAppQueueable(List<Valentine__c> recList) {
        this.records = recList;
    }

    public void execute(QueueableContext context) {

        Http http = new Http();

        for(Valentine__c rec : records) {

            // 👉 Change phone logic if stored in field later
            String phoneNumber = '+918010623232';

            String message = '*New ❤️ Responce sent by :*\n' + rec.Name +'\n*💌 :* \n'+rec.Love_Responce__c;

            HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:TwilioWhatsAppCredential');
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/x-www-form-urlencoded');

            String body =
                'From=' + EncodingUtil.urlEncode('whatsapp:+14155238886', 'UTF-8') +
                '&To=' + EncodingUtil.urlEncode('whatsapp:' + phoneNumber, 'UTF-8') +
                '&Body=' + EncodingUtil.urlEncode(message, 'UTF-8');

            req.setBody(body);

            HttpResponse res = http.send(req);

            System.debug('Twilio Status: ' + res.getStatusCode());
            System.debug('Twilio Response: ' + res.getBody());
        }
    }
}