trigger ContractAutomation on Contract (after update) {
    if(Trigger.isAfter && Trigger.isUpdate){
        ContractService.handleContractAccUpdate(Trigger.new, Trigger.oldMap);
    }
}