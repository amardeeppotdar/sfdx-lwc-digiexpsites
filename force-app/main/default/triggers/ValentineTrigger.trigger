trigger ValentineTrigger on Valentine__c (after insert) {
	/*for(Valentine__c rec : Trigger.New){
        TwilioWhatsAppSender.sendMessageFuture(
            'whatsapp:+918010623232',
            'New Valentine record created by ' + rec.Name+
            ', Message : '+rec.Love_Responce__c 
*/

    if(Trigger.isAfter && Trigger.isInsert) {
        System.enqueueJob(new TwilioWhatsAppQueueable(Trigger.New));
    }

}