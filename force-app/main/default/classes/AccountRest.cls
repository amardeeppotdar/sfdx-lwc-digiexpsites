/**
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
* Class Name      : accounts
* Author          : Aarav Mehta
* Created Date    : Mar 6, 2026
* Last Modified By: Aarav Mehta
* Last Modified On: Mar 6, 2026
* Description     : This class implements to interact with Salesforce data through APIs.
*					Url - https://yourDomain.my.salesforce.com/services/apexrest/accounts
*  
* Change History  :
*  Date         │     Author      │   Change
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
*  Mar 6, 2026  │ Aarav Mehta │ Initial version
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
*/

@RestResource(urlMapping='/accounts/*')
global with sharing class AccountRest {
    
    @HttpGet
    global static void doGet() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        Integration_Log__c log = new Integration_Log__c();
        log.Request_Body__c = req.requestBody.toString();
        log.Endpoint__c = req.requestURI;
        log.Integration_Name__c = 'APEX REST API';
        log.HTTP_Method__c = 'GET';
        log.SObject_Name__c = 'Account';

        try{
            String accId = req.requestURI.substringAfterLast('/');
            Account acc = [
                SELECT Id, Name, Industry,
                (SELECT Id, FirstName, LastName, Email
                 FROM Contacts)
                FROM Account
                WHERE Id = :accId
                LIMIT 1
            ];
            String accStr = JSON.serialize(acc);
            res.responseBody = Blob.valueOf(accStr);
            res.statusCode = 200;
            log.Status__c = 'Success';
            log.Response__c = accStr;
            log.HTTP_Status_Code__c = res.statusCode;
            Insert log;
        }
        catch(Exception e){
            res.statusCode = 400;
            res.responseBody = Blob.valueOf('Account not found');
            log.Status__c = 'Failed';            
            log.Response__c = 'Account not found';
            log.HTTP_Status_Code__c = res.statusCode;
            log.Error_Message__c = e.getMessage();
            Insert log;
        }
    }
    
    @HttpPost
    global static String doPost() {
        RestRequest req = RestContext.request;
        Blob body = req.requestBody;
        String bodyStr = body.toString();
        Map<String,Object> data = (Map<String,Object>) JSON.deserializeUntyped(bodyStr);
        
        Account acc = new Account();
        acc.Name = (String) data.get('Name');
        acc.Industry = (String) data.get('Industry');
        Insert acc;
        Contact con = new Contact();
        con.AccountId = acc.Id;
        con.Email = (String) data.get('Email');
        con.FirstName = (String) data.get('FirstName');
        con.LastName = (String) data.get('LastName');
        Insert con;
        RestResponse res = RestContext.response;
        return 'Account and related contact created.';
    }
    
    @HttpDelete
    global static String doDelete() {
        RestRequest req = RestContext.request;
        String id = req.requestURI.substringAfterLast('/');
        Account acc = [
            SELECT Id, Name
            FROM Account
            WHERE Id =:id
            LIMIT 1
        ];
        delete acc;
        RestResponse res = RestContext.response;
        return 'Deleted Account - '+acc;           
    }
    @HttpPut
    global static String doPut() {
        RestRequest req = RestContext.request;
        Blob body = req.requestBody;
        String bodyStr = body.toString();
        Map<String,Object> data = (Map<String,Object>) JSON.deserializeUntyped(bodyStr);
        String id = req.requestURI.substringAfterLast('/');
        Account acc = [
            SELECT Id, Name, Industry
            FROM Account
            WHERE Id =:id
            LIMIT 1
        ];
        acc.Name = (String) data.get('Name');
        acc.Industry = (String) data.get('Industry');
        update acc;
        RestResponse res = RestContext.response;
        return 'Updated Account - '+acc;           
    }
}