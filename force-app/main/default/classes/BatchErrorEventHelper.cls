public with sharing class BatchErrorEventHelper {
    public static void handleErrorEvent(List<SObject> newEvents) {
    List<BatchApexErrorEvent> events = (List<BatchApexErrorEvent>)newEvents;
        Set<Id> batchJobIds = new Set<Id>();
        for(BatchApexErrorEvent evt : events) {
            batchJobIds.add(evt.AsyncApexJobId);
        }
        
        Map<Id, AsyncApexJob> batchJobs = new Map<Id, AsyncApexJob>(
            [
                SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems, CreatedById, ApexClass.Name
                FROM AsyncApexJob 
                WHERE Id 
                IN :batchJobIds
            ]
        );
        
        for(BatchApexErrorEvent evt : events) {
            AsyncApexJob job = batchJobs.get(evt.AsyncApexJobId);
            if(job != null && job.ApexClass.Name == 'BatchErrorEvent') {
                List<Task> errorTasks = new List<Task>();
                for(String item : evt.JobScope.split(',')) {
                    Task errorTask = new Task();
                    errorTask.Subject = 'Batch Apex Error on: ' + job.ApexClass.Name;
                    errorTask.Description = 'Number of Errors: ' + job.NumberOfErrors + '\n' +
                                            'Job Items Processed: ' + job.JobItemsProcessed + '\n' +
                                            'Total Job Items: ' + job.TotalJobItems + '\n' +
                                            'Created By: ' + job.CreatedById + '\n' +
                                            'Failed Item: ' + item;
                    errorTask.Priority = 'High';
                    errorTask.Status = 'Not Started';
                    errorTask.ActivityDate = System.today();
        			User userDetails = [SELECT Id, Name FROM User WHERE username = 'amardeeppotdar@agentforce.com'];
        			errorTask.OwnerId = userDetails.Id;
                    errorTasks.add(errorTask);
                }
                insert errorTasks;
            }
        }        
    }
}