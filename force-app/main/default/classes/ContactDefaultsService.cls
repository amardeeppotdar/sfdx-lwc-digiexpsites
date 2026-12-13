public class ContactDefaultsService {
    public static void applyDefaultPhoneFromAccount(List<Contact> contacts){
        //Get Accounts and Map Account Id with Its Phone Number
        Map<Id, String> accIdToPhone = new Map<Id, String>();
        For (Account acc : [SELECT Id, Phone FROM Account]) {
            accIdToPhone.put(acc.Id, acc.Phone);
        }
        
        //Check Contact's Phone Number, 
        //If Null then Assign Phone Number of It's Parent Account 
        For(Contact con : contacts){
            If(con.Phone == null && accIdToPhone.containsKey(con.AccountId)){
                con.Phone = accIdToPhone.get(con.AccountId);
            }
        }
    }
}