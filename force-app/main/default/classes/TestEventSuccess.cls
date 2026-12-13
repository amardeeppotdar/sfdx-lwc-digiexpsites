@IsTest
public with sharing class TestEventSuccess {
    @IsTest
    static void testOnFailed() {
        // Create a mock failure result
         List<Notification__e> events = new List<Notification__e>();
        Notification__e event = new Notification__e(Title__c = 'Event with task 1', Message__c = 'This is a task message');
        events.add(new Notification__e(Title__c = 'Event task for India', Message__c = 'This is a task message for India'));
        events.add(event);
        EventSuccess callback = new EventSuccess();
        List<Database.SaveResult> results = EventBus.publish(events, callback);
        Test.getEventBus().fail();
        // Verify that the task was created successfully
        List<Task> tasks = [SELECT Id, Subject, Description FROM Task WHERE Subject = 'Event Publish Failed Result'];
        System.assertEquals(1, tasks.size(), 'Task creation failed');
        }

    @IsTest
    static void testOnSuccess() {
        // Create a mock success result
         List<Notification__e> events = new List<Notification__e>();
        Notification__e event = new Notification__e(Title__c = 'Event with task 1', Message__c = 'This is a task message');
        events.add(new Notification__e(Title__c = 'Event task for India', Message__c = 'This is a task message for India'));
        events.add(event);
        EventSuccess callback = new EventSuccess();
        // we can use test.startTest() and test.stopTest() to simulate the asynchronous behavior of the event bus
        // intead of using Test.getEventBus().deliver() which is not available in the current context
        List<Database.SaveResult> results = EventBus.publish(events, callback);
        Test.getEventBus().deliver();
        // Verify that the task was created successfully
        List<Task> tasks = [SELECT Id, Subject, Description FROM Task WHERE Subject = 'Event Publish Result Successfuly'];
        System.assertEquals(1, tasks.size(), 'Task created successfully');
        }
}