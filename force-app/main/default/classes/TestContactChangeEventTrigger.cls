@isTest
public with sharing class TestContactChangeEventTrigger {
    @isTest
    static void testhandleContactChangeEvent() {
        Test.enableChangeDataCapture();
        Test.startTest();
        // Create a test Contact record
        Contact testContact = new Contact(FirstName = 'Test', LastName = 'User', Email = 'test.user@example.com');
        insert testContact;
        Contact updatedContact = [SELECT Id, FirstName, LastName, Email FROM Contact WHERE Id = :testContact.Id];
        updatedContact.FirstName = 'Updated';
        updatedContact.Email = 'test.updated@example.com';
        update updatedContact;
        Test.stopTest();
    }
}