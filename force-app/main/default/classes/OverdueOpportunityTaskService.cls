public class OverdueOpportunityTaskService {
    public static void createFollowupTasksForOverdueOpps(Set<Id> oppIdSet) {

        // Validate input to avoid unnecessary SOQL & DML
        if (oppIdSet == null || oppIdSet.isEmpty()) {
            return;
        }

        // Query overdue Opportunities
        List<Opportunity> oppList = [
            SELECT Id, OwnerId, CloseDate, StageName, Name
            FROM Opportunity
            WHERE Id IN :oppIdSet
            AND CloseDate < :System.today()
        ];

        // Prepare list of Tasks to insert
        List<Task> taskList = new List<Task>();

        for (Opportunity op : oppList) {
            // Exclude closed Opportunities
            if (
                op.StageName != 'Closed Won' &&
                op.StageName != 'Closed Lost'
            ) {
                Task tsk = new Task();
                tsk.Subject  = 'Follow up on overdue opportunity: ' + op.Name;
                tsk.WhatId   = op.Id;        // Related record (Opportunity)
                tsk.OwnerId  = op.OwnerId;  // Assign task to Opportunity owner
                tsk.Status   = 'Not Started';
                tsk.Priority = 'Normal';

                taskList.add(tsk);
            }
        }

        // Perform DML only if Tasks exist
        if (!taskList.isEmpty()) {
            insert taskList;
        }
    }
}