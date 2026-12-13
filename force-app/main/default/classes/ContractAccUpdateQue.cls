public class ContractAccUpdateQue implements Queueable{
    private List<Contract> contrList; 
    private Map<Id, Contract> contraOldMap;
    
    public ContractAccUpdateQue (
        List<Contract> contrList, 
        Map<Id, Contract> contraOldMap
    ){
        this.contrList = contrList;
        this.contraOldMap = contraOldMap;
    }
    
    public void execute(QueueableContext qc){
        Set<Id> accIds = new Set<Id> ();
        for(Contract contr : contrList){
            Contract contrOld = contraOldMap.get(contr.Id);
            if(contr.Status != null &&
               contrOld.Status != contr.Status &&
               contr.Status == 'Activated'
              ){
                  accIds.add(contr.AccountId);
              }
        }
        
        if(!accIds.isEmpty()){
            Database.executeBatch(new ContractAccUpdateBatch(accIds), 200);
        }
    }
    
    public static void enqueueUpdateAcc(
        List<Contract> contrList, 
        Map<Id, Contract> contraOldMap
    ){
        if(contrList != null && !contrList.isEmpty()){
            System.enqueueJob(new ContractAccUpdateQue(contrList, contraOldMap));
        }
    }
}