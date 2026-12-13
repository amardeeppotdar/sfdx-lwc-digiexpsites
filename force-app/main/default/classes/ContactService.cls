public class ContactService {
    public static void validateEmail(List<Contact> conList){
        if(conList == null || conList.isEmpty()){
               return;
           }
        for(Contact con : conList){
            if(String.isBlank(con.Email)){
                con.addError('Please fill a valid email address.');
            }
        }
    }
    
    public static void preventPrimaryContactDelete(List<Contact> conList){
        if(conList == null || conList.isEmpty()){
            return;
        }
        
        for(Contact con : conList){
            if(con.Is_Primary__c){
                con.addError('Primary contact can not be deleted.');
            }
        }
    }
}