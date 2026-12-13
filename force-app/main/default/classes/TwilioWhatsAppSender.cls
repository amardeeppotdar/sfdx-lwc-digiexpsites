public class TwilioWhatsAppSender {
    
    @future(callout=true)
    public static void sendMessageFuture(String toNumber, String messageBody) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:TwilioWhatsAppCredential');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        req.setBody('From=whatsapp:+14155238886' +
                    '&To=whatsapp:' + toNumber +
                    '&Body=' + EncodingUtil.urlEncode(messageBody, 'UTF-8'));
        
        Http http = new Http();
        HttpResponse res = http.send(req);
        System.debug('Twilio Response: ' + res.getBody());
    }
}