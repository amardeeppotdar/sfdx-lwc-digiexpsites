trigger BatchErrorEventTrigger on BatchApexErrorEvent (after insert) {
    if(Trigger.isAfter && Trigger.isInsert){
        BatchErrorEventHelper.handleErrorEvent(Trigger.New);
    }
}