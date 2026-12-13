trigger OpportunityAutomation on Opportunity (
    after insert, 
    after update, 
    before insert, 
    before update) {
        if (Trigger.isAfter && Trigger.isInsert) {
            OpportunityService.createTaskForNewOpp(Trigger.new);
        }
        
        if (Trigger.isAfter && Trigger.isUpdate) {
            //OpportunityService.updateLastDealDate(Trigger.new, Trigger.oldMap);
            //OpportunityService.autoUpdateAccount(Trigger.new);
            OpportunityService.handleOppAccAsync(Trigger.new, Trigger.oldMap);
        }
        if (Trigger.isBefore && (Trigger.isUpdate || Trigger.isInsert)) {
            OpportunityService.validateDiscount(Trigger.new);
        }
    }