public with sharing class ContactChangeEventHandler {
    public static void handleContactChangeEvent(List<ContactChangeEvent> conChangeList){
        for(ContactChangeEvent conEvent : conChangeList){
            // Implement your logic here to handle the ContactChangeEvent
            // For example, you can log the changes or perform some actions based on the event data
            System.debug('Contact Change Event: ' + conEvent);
            EventBus.ChangeEventHeader header = conEvent.ChangeEventHeader;
            System.debug('Change Type: ' + header.changeType);
            System.debug('Changed Fields: ' + header.changedFields);
            System.debug('Record ID: ' + header.recordIds);
            System.debug('Entity Name: ' + header.entityName);
            System.debug('Committed by: ' + header.commitUser);
            System.debug('Commit Timestamp: ' + header.commitTimestamp);

            System.debug('Contact Name: ' + conEvent.Name);
            System.debug('Contact Email: ' + conEvent.Email);
        }
    }
}