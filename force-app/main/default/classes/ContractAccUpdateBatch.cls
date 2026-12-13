public class ContractAccUpdateBatch implements Database.Batchable<SObject>{
    private Set<Id> accIds;
    public ContractAccUpdateBatch(Set<Id> accIds){
        this.accIds = accIds;
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc){
        return Database.getQueryLocator([
            SELECT Id, Last_Active_Contract_Date__c
            FROM Account
            WHERE Id IN : accIds
            AND Is_Contract_Processed__c = false
        ]);
    }
    
    public void execute (Database.BatchableContext bc, List<SObject> scope){
        List<Account> accList = (List<Account>) scope;
        if(accList != null && !accList.isEmpty()){
            for(Account acc : accList){
                acc.Last_Active_Contract_Date__c = System.Today();
                acc.Is_Contract_Processed__c = true;
            }
        }
        
        if(accList != null && !accList.isEmpty()){
            update accList;   
        }
    }
    
    public void finish(Database.BatchableContext bc){
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        email.setToAddresses(new List<string>{'admin@sf.com'});
        email.setSubject('Contract Account Updated Batch Finished');
        email.setPlainTextBody('Contract Account Updated Batch Finished at ');
        Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{email});
        System.debug('Contract Account Updated Batch Finished');
    }
}