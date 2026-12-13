public class OppAccUpdateQueue implements Queueable {

    // Holds latest Opportunity records (Trigger.new)
    private List<Opportunity> oppList;

    // Holds old Opportunity records (Trigger.oldMap)
    private Map<Id, Opportunity> oppOldMap;

    // Constructor (Store trigger data)
    public OppAccUpdateQueue(
        List<Opportunity> oppList,
        Map<Id, Opportunity> oppOldMap
    ) {
        this.oppList = oppList;
        this.oppOldMap = oppOldMap;
    }

    /**
     * Static helper method to enqueue the Queueable job
     * Keeps trigger/service layer clean
     */
    public static void enqueueRecords(
        List<Opportunity> oppList,
        Map<Id, Opportunity> oppOldMap
    ) {
        // Defensive check to avoid unnecessary async execution
        if (oppList != null && !oppList.isEmpty()) {
            System.enqueueJob(
                new OppAccUpdateQueue(oppList, oppOldMap)
            );
        }
    }

    //Async execution logic
    public void execute(QueueableContext qc) {

        // Collect unique Account Ids to avoid duplicate processing
        Set<Id> accIds = new Set<Id>();

        for (Opportunity opp : oppList) {

            // Get the old version of the Opportunity
            Opportunity oppOld = oppOldMap.get(opp.Id);

            // Safety check + business condition
            if (oppOld != null &&
                opp.StageName != oppOld.StageName &&
                opp.StageName == 'Closed Won' &&
                opp.AccountId != null
            ) {
                accIds.add(opp.AccountId);
            }
        }

        // Delegate heavy processing to Batch Apex
        if (!accIds.isEmpty()) {
            Database.executeBatch(
                new oppAccUpdateBatch(accIds),
                200
            );
        }
    }
}