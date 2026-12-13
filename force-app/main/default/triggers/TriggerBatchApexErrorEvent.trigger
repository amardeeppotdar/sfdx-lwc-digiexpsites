trigger TriggerBatchApexErrorEvent on BatchApexErrorEvent (after insert) {
    if(Trigger.isAfter && Trigger.isInsert) {
        
    }
}