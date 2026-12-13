public class ContractAccUpdateSchedule implements Schedulable{
    public void execute (SchedulableContext sc){
        List<Contract> contrList = [
            SELECT Id, AccountId
            FROM Contract
            WHERE ActivatedDate = TODAY
            AND AccountId != null
            WITH USER_MODE
        ];
        
        Set<Id> accIds = new Set<Id> ();
        if(!contrList.isEmpty()){
            for(Contract contr : contrList){
                accIds.add(contr.AccountId);
            }
        }
        
        if(accIds != null && !accIds.isEmpty()){
            Database.executeBatch(new ContractAccUpdateBatch(accIds), 200);
        }
    }
}