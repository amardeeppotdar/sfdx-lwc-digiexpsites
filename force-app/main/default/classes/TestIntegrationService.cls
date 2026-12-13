/**
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
* Class Name      : TestIntegrationService
* Author          : Aarav Mehta
* Created Date    : Feb 27, 2026
* Last Modified By: Aarav Mehta
* Last Modified On: Feb 27, 2026
* Description     : This class implements to test HttpEngine class
*  
* Change History  :
*  Date          │  	 Author       │   Change
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
*  Feb 27, 2026  │ Aarav Mehta   │ Initial version
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
*/

@isTest
global class TestIntegrationService {
    global class TestIntegrationServiceMock implements HttpCalloutMock{
        global HttpResponse respond(HttpRequest req){
            HttpResponse res = new HttpResponse();
            res.setBody('Success');
            res.setStatusCode(200);
            return res;
        }
    }
    
    global class TestIntegrationServiceMockError implements HttpCalloutMock{
        global HttpResponse respond (HttpRequest req){
            HttpResponse res = new HttpResponse();
            res.setBody('Error : Internal Server Error');
            res.setStatusCode(500);
            return res;
        }
    }
    @testSetup static void setup() {
        Integer count = 0;
        List<Lead> newLeads = new List<Lead>();
        Do{
            Lead ld = new Lead();
            ld.Salutation = 'Mr.';
            ld.LastName = 'Test Lead '+count;
            ld.Company = 'Test Class';
            ld.Status = 'Open - Not Contacted';
            newLeads.add(ld);
            count++;
        }while(count < 10);
        insert newLeads;
    }
    
    @isTest
    static void testSendRequest() {
        
        List<Lead> newLeads = [
            SELECT Id
            FROM Lead
            WHERE LastName LIKE 'Test Lead%'
            LIMIT 5
        ];
        for(Lead ld : newLeads) ld.PostalCode = '411001';
        Test.setMock(HttpCalloutMock.class, new TestIntegrationServiceMock());
        Test.startTest();
        IntegrationService.enqueueIntegrationJob('Test', null, newLeads, null);
        Test.stopTest(); // Executes Queueable
        
        List<Integration_Log__c> logs = [
            SELECT Id, HTTP_Status_Code__c
            FROM Integration_Log__c
        ];
        
        System.assertEquals(1, logs.size(), 'Log should be created');
        System.assertEquals(200, logs[0].HTTP_Status_Code__c);
    }
    
    @isTest
    static void testSendRequestError() {
        
        List<Lead> newLeads = [
            SELECT Id
            FROM Lead
            WHERE LastName LIKE 'Test Lead%'
            LIMIT 5
        ];
        
        Test.setMock(HttpCalloutMock.class, new TestIntegrationServiceMockError());
        
        Test.startTest();
        IntegrationService.enqueueIntegrationJob('Test', null, newLeads, null);
        Test.stopTest();
        
        List<Integration_Log__c> logs = [
            SELECT Id, HTTP_Status_Code__c
            FROM Integration_Log__c
        ];
        
        System.assertEquals(1, logs.size(), 'Log should be created');
        System.assertEquals(500, logs[0].HTTP_Status_Code__c);
    }
}