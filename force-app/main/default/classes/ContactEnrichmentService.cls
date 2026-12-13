public class ContactEnrichmentService {
    public static void syncAccountFieldsToContacts(Set<Id> conIdSet){
        //Query Contacts with Account fields for set of Contact Ids
        List<Contact> conList = [
            Select Id, AccountId, Account.Industry, Account.Type
            From Contact
            Where Id IN:conIdSet
        ];
        
        //Assign value to Contact's custom field
        For(Contact con : conList){
            if(con.Account != null){
                con.Account_Industry__c = con.Account.Industry;
                con.Account_Type__c = con.Account.Type;
            }
        }
        //Single Update
        Update conList;
    }
}