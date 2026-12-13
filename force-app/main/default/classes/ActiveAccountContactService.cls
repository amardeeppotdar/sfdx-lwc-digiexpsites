public class ActiveAccountContactService {
    public static void insertContactsForActiveAccounts(List<Contact> conList){
        //Set of Input Contact's Account Ids
        Set<Id> conAccIdSet = new set<Id>();
        For(Contact Con : conList) conAccIdSet.add(con.AccountId);
        
        //Filtered List of Input Contact's Accounts having Active = Yes 
        List<Account> accList = [
            Select Name, Active__c, Id
            From Account
            Where Active__c = :'Yes' AND
            Id IN :conAccIdSet
        ];
        
        //Map of Filtered Account Id and Account
        //We can take set of Filtered Account Id
        Map<Id,Account> accountMap = new Map<Id,Account>();
        For(Account acc : accList) accountMap.put(acc.Id,acc);
        
        //Insert Contact for Filtered Accounts Only
        List<Contact> conListInsert = new List<Contact>();
        For(Contact cont : conList){
            If(accountMap.containsKey(cont.AccountId)){
                conListInsert.add(cont);
            }
        }
        Insert conListInsert;  
    }
}