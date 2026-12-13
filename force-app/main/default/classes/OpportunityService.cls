public class OpportunityService {
    public static void createTaskForNewOpp(List<Opportunity> oppList){
        
        if(oppList == null || oppList.isEmpty()) return;
        
        List<Task> taskList = new List<Task>();
        for(Opportunity opp : oppList){
            Task tsk = new Task();
            tsk.Subject = 'Follow up on '+ opp.Name;
            tsk.ActivityDate = system.today().addDays(10);
            tsk.OwnerId = opp.OwnerId;
            tsk.WhatId = opp.Id;
            taskList.add(tsk);
        }
        
        if(!taskList.isEmpty()){
            insert taskList;
        }
    }
    //==================================================================
    public static void updateLastDealDate(
        List<Opportunity> oppList,
        Map<Id, Opportunity> oldMap
    ){
        if(oppList == null || oppList.isEmpty() || oldMap == null) return;
        
        Set<Id> accIds = new Set<Id> ();
        for(Opportunity opp : oppList) {
            if(opp.AccountId != null &&
               oldMap.containsKey(opp.Id) &&
               opp.StageName == 'Closed Won' &&
               oldMap.get(opp.Id).StageName != 'Closed Won'
              ){
                  accIds.add(opp.AccountId);
              }
        }
        
        if (accIds.isEmpty()) return;
        
        Map<Id, Account> accMap = new Map<Id, Account> ([
            SELECT Id, Last_Won_Date__c
            FROM Account
            WHERE Id IN :accIds
        ]);
        
        List<Account> accList = new List<Account>();
        for(Opportunity opp : oppList) {
            if(accMap.containsKey(opp.AccountId) &&
               opp.StageName == 'Closed Won' &&
               oldMap.get(opp.Id).StageName != 'Closed Won'){
                   
                   Account acc = accMap.get(opp.AccountId);
                   
                   if(acc != null &&
                      (acc.Last_Won_Date__c == null ||
                       opp.CloseDate > acc.Last_Won_Date__c)){
                           acc.Last_Won_Date__c = opp.CloseDate;
                           accList.add(acc);
                       }
               }
        }
        
        if(!accList.isEmpty()) update accList;
        
    }
    //==================================================================

    public static void validateDiscount(List<Opportunity> oppList){
        if(oppList == null || oppList.isEmpty()) return;
        
        Opportunity_Validation__mdt oppDiscount = Opportunity_Validation__mdt.getInstance('Discount_Rule');
        if (oppDiscount == null || !oppDiscount.Is_Active__c) return;
        for(Opportunity opp : oppList){
            if(opp.Discount__c > oppDiscount.Max_Discount__c){
                opp.Discount__c.addError(oppDiscount.Error_Message__c);
            }
        }
    }
    //==================================================================

    public static void autoUpdateAccount(List<Opportunity> oppList){
        if(oppList == null || oppList.isEmpty()) return;
        
        // Collect Account Ids first (cannot add Id to List<Account>)
        Set<Id> accIds = new Set<Id>();
        for (Opportunity opp : oppList) {
            if (opp.AccountId != null) {
                accIds.add(opp.AccountId);
            }
        }
        if (!accIds.isEmpty()) {
            // Query Accounts directly using Ids and update
            List<Account> accounts = [
                SELECT Id, Is_Updated__c
                FROM Account
                WHERE Id IN :accIds
            ];
            // Update the Name
            for (Account acc : accounts) {
                acc.Is_Updated__c = true;
            }            
            if (!accounts.isEmpty()) Database.update(accounts, false);
        }
    }
    
    public static void handleOppAccAsync(
        List<Opportunity> oppList,
        Map<Id, Opportunity> oppOldMap
    ){
        if(oppList != null && !oppList.isEmpty()){
            OppAccUpdateQueue.enqueueRecords(oppList, oppOldMap);
        }
    }
}