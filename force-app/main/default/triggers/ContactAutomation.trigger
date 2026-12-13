trigger ContactAutomation on Contact (before insert, before update, before delete) {
    if (Trigger.isBefore && (Trigger.isInsert || Trigger.isUpdate)) {
        ContactService.validateEmail(Trigger.new);
    }
    
    if (Trigger.isBefore && Trigger.isDelete) {
        ContactService.preventPrimaryContactDelete(Trigger.old);
    }
}