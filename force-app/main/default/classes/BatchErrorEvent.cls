public with sharing class BatchErrorEvent implements Database.Batchable<SObject>, Database.RaisesPlatformEvents{
    public Database.QueryLocator start (Database.BatchableContext bc) {
        return Database.getQueryLocator(
                'SELECT Id, Name FROM Account WHERE Industry = \'Energy\''
        );
    }

    public void execute(Database.BatchableContext bc, List<Account> accList){
        for(Account acc : accList){
            acc.Name = null;
        }
        update accList;
    }

    public void finish(Database.BatchableContext bc){
        system.debug('Batch Apex Job Finished');
    }
}