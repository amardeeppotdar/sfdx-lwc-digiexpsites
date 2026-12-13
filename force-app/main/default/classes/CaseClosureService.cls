public class CaseClosureService {
    public static void closeCasesWithReason(Set<Id> caseIds, String reason){
        List<Case> caseList = [
            Select Status, Closed_Reason__c, Subject
            From Case
            Where Id IN :caseIds
        ];
        
        If(!caseIds.isEmpty()){
            for(Case cs : caseList){
                cs.Status = 'Closed';
                cs.Closed_Reason__c = reason;
            }
        }
        Update caseList;
    }
}