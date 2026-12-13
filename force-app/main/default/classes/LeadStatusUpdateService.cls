public class LeadStatusUpdateService {
    public static void updateHotLeadsStatus(Set<Id> ids){
        //List of Leads of given id set and Hot Rating
        List<Lead> ldList = [
            Select Status, Rating
            From Lead
            Where Id IN :ids AND Rating = 'Hot'
        ];
        
        if(ldList.isEmpty()) return;
           
        Set<Id> ldIds = new Set<Id>();
        
        //Collect lead ids to be updated
        For(Lead ld : ldList) ldIds.add(ld.Id);
        
        //Call Queueable class method to enqueue job
        UpdateHotLeadsStatusQue.enqueueLead(ldIds);
    }
}