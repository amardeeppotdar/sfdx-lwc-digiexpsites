public class ContractService {
    public static void handleContractAccUpdate(
        List<Contract> contrList, 
        Map<Id, Contract> contraOldMap
    ){
        if(contrList != null && !contrList.isEmpty()){
            ContractAccUpdateQue.enqueueUpdateAcc(contrList, contraOldMap);
        }
    }
}