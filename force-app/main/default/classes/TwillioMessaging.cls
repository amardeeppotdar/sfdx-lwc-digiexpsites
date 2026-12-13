public with sharing class TwillioMessaging implements Queueable, Database.AllowsCallouts {
    private String toPhoneNumber;
    private String messageBody;
    public TwillioMessaging(String toPhoneNumber, String messageBody) {
        this.toPhoneNumber = toPhoneNumber;
        this.messageBody = messageBody;
    }

    public void execute(QueueableContext context) {
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:TwilioWhatsAppCredential');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/x-www-form-urlencoded');

        String body = 'From=' + EncodingUtil.urlEncode('+13185043721', 'UTF-8') +
                      '&To=' + EncodingUtil.urlEncode(toPhoneNumber, 'UTF-8') +
                      '&Body=' + EncodingUtil.urlEncode(messageBody, 'UTF-8');
        req.setBody(body);

        HttpResponse res = http.send(req);
        System.debug('Twilio Response: ' + res.getStatus() + ' ' + res.getBody());

    }
}