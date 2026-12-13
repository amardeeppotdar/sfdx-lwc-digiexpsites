@isTest
public with sharing class TestPlatformEvent {
   @isTest
    static void testPublishEvent() {
        Test.startTest();
        PlatformEvent.publishEvent();
        Test.stopTest();
        
        // Verify that the events were published successfully
        // we can not query the platform events directly, but we can check if the tasks were created successfully
        List<Task> tasks = [SELECT Id, Subject, Description FROM Task WHERE Subject IN ('Event Publish Result Successfuly', 'Event Publish Failed Result')];
        System.assertEquals(1, tasks.size(), 'Task creation failed');
    }
        
}