public class UpdateHotLeadsStatusQue implements Queueable{
    private Set<Id> ldIds;
    public UpdateHotLeadsStatusQue(Set<Id> ldIds){
        this.ldIds = ldIds;
    }
    public void execute(QueueableContext qc){
        //Collect lead if Rating Hot
        if(!ldIds.isEmpty()){
            List<Lead> ldList = [
                SELECT Id, Status
                FROM Lead
                WHERE Id IN :ldIds
                AND Rating = 'Hot'
            ];
            //Assign status 'Working - Contacted'
            for(Lead ld : ldList){
                ld.Status = 'Working - Contacted';
            }
            
            update ldList;
        }
    }
    
    public static void enqueueLead(Set<Id> ldIds){
        if(!ldIds.isEmpty()){
            System.enqueueJob(new UpdateHotLeadsStatusQue(ldIds));
        }
    }
}