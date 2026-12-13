public with sharing class PlatformEvent {
    public static void publishEvent() {
        List<Notification__e> events = new List<Notification__e>();
        Notification__e event = new Notification__e(Title__c = 'Event with task 1', Message__c = 'This is a task message');
        events.add(new Notification__e(Title__c = 'Event task for India', Message__c = 'This is a task message for India'));
        events.add(event);
        EventSuccess callback = new EventSuccess();
        Database.SaveResult[] results = EventBus.publish(events, callback);
        for (Database.SaveResult result : results) {
            if (result.isSuccess()) {
                System.debug('Successfully published event: ' + result.getId());
            } else {
                System.debug('Failed to publish event: ' + result.getErrors()[0].getMessage());
            }
        }
    }
}