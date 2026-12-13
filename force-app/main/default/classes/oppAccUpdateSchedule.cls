public class oppAccUpdateSchedule implements Schedulable {
    /*
     * This method is invoked by Salesforce based on the cron expression
     */
    public void execute(SchedulableContext sc) {

        // Holds unique Account Ids to be processed
        Set<Id> accIds = new Set<Id>();

        /**
         * Query Opportunities that:
         *  - Are in Closed Won stage
         *  - Were modified today (captures stage change today)
         *  - Are linked to an Account
         */
        List<Opportunity> oppList = [
            SELECT Id,
                   AccountId,
                   CloseDate
            FROM Opportunity
            WHERE StageName = 'Closed Won'
              AND LastModifiedDate = TODAY
              AND AccountId != null
        ];

        // Extract Account Ids from Opportunities
        if (!oppList.isEmpty()) {
            for (Opportunity opp : oppList) {
                accIds.add(opp.AccountId); // Set prevents duplicates
            }
        }

        /**
         * Invoke Batch Apex only when there is work to do
         */
        if (!accIds.isEmpty()) {
            Database.executeBatch(
                new oppAccUpdateBatch(accIds),
                200 // Batch size
            );
        }
    }
}