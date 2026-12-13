public class LeadValidationInsertService {
    public static void insertValidLeads(List<Lead> leadList){
        //Validation
        If(leadList.isEmpty()){
            Return;
        }
        //Insert Leads having Company and Email
        List<Lead> ldInsertList = new List<Lead> ();
        For(Lead ld : leadList){
            If(ld.Company != null && ld.Email != null){
                ldInsertList.add(ld);
            }
            else{
                //Debug log of Invalid Leads
                system.debug('Invalid Lead '+leadList.indexOf(ld)+':'+ld);
            }
        }
        Insert ldInsertList;
    }
    
    public static Boolean isBlank(string str){
        Boolean isTrue = false;
        if(String.isBlank(str)){
            isTrue = True;
        }
        return isTrue;
    }
}