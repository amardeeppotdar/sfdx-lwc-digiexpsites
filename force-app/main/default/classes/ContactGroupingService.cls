public class ContactGroupingService {
    public static Map<Id, List<Contact>> getContactsByAccount(Set<Id> accountIds){
        Map<Id, List<Contact>> accRelatedContacts = new Map<Id, List<Contact>>();
        //Verification
        if (accountIds == null || accountIds.isEmpty()) {
            return accRelatedContacts;
        }
        //Mapping Account Ids with Related Contact List 
        List<Contact> conList = [
                Select FirstName, LastName, Email, AccountId 
                From Contact
                Where AccountId =:accountIds
            ];
        for(Contact con : conList){
            if(!accRelatedContacts.containsKey(con.AccountId)){
                accRelatedContacts.put(con.AccountId, new List<Contact>());
            }
            accRelatedContacts.get(con.AccountId).add(con);
        }
        return accRelatedContacts;
    } 
}