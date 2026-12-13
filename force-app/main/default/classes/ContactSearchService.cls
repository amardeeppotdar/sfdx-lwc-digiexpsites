public class ContactSearchService {
    public static List<Contact> getContactsByEmailDomain(String domain){
        List<Contact> conList = [
            Select FirstName, LastName, Email
            From Contact
            Where Email
            Like :('%'+'@'+ domain +'%')
        ];
        return conList;
    }
}