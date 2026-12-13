trigger ContactChangeEventTrigger on ContactChangeEvent (after insert) {
    if(trigger.isAfter && trigger.isInsert) {
        ContactChangeEventHandler.handleContactChangeEvent(trigger.new);
    }
}