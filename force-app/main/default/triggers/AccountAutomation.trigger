trigger AccountAutomation on Account (before insert) {
    if (Trigger.isBefore && Trigger.isInsert) {
        AccountService.setAccountRating(Trigger.new);
    }
}