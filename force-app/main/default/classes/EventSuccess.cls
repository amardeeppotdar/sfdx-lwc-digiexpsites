public with sharing class EventSuccess
    implements EventBus.EventPublishSuccessCallback, EventBus.EventPublishFailureCallback
{
    
    public void onSuccess(EventBus.SuccessResult result) {
        List<String> uuidList = result.getEventUuids();
        insertTask(uuidList, true);
    }

    public void onFailure(EventBus.FailureResult result) {
        List<String> uuidList = result.getEventUuids();
        insertTask(uuidList, false);
    }

    public void insertTask(List<String> uuidList, Boolean isSuccess) {
        String uuid = '';
        for(String u : uuidList) {
            uuid += u + ', \n';
        }   
        Task t = new Task();
        if(isSuccess == true) {
            t.Subject = 'Event Publish Result Successfuly';
            t.Description = 'Total platform event published : '+ uuidList.size() +
                            '\nList of Event published successfully with UUID: \n' + uuid;
        }
        else {
            t.Subject = 'Event Publish Failed Result';
            t.Description = 'Total platform event published : '+ uuidList.size() +
                            '\nList of Event publish failed with UUID: \n' + uuid;        
                        }
        t.Priority = 'Normal';
        t.ActivityDate = System.today();
        User userDetails = [SELECT Id, Name FROM User WHERE username = 'amardeeppotdar@agentforce.com'];
        t.OwnerId = userDetails.Id;
           try{
            insert t;
        }catch (Exception e) {
            System.debug('Error while inserting task: ' + e.getMessage());
        }
    }
}