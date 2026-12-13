public class LeadDedupService {
    public static List<Lead> removeDuplicateEmails(List<Lead> ldInputList){
        //Import Existing Lead List
        List<Lead> ldList = [
            Select FirstName, LastName, Email, Company
            From Lead
        ];
        
        //Unique set of Existing Emails
        Set<String> ldExistEmailSet = new Set<String>();
        for(Lead eld:ldList) ldExistEmailSet.add(eld.Email);
        
        //Unique set of Input Leads
        Set<Lead> ldInputSet = new Set<Lead>(); 
        for(Lead ild:ldInputList) ldInputSet.add(ild);
        
        //List of Unique Lead List to be return
        List<Lead> ldUniqueList = new List<Lead>();
        for(Lead uld : ldInputSet){
            if(!ldExistEmailSet.contains(uld.Email) && ldExistEmailSet.add(uld.Email)){
                ldUniqueList.add(uld);
            }
        }
        return ldUniqueList;
    }
}