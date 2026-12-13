trigger StreamAPITrigger on Notification__e (after insert) {
    for(Notification__e note : Trigger.new) {
        System.debug('Received event: ' + note.Title__c);
    }
}