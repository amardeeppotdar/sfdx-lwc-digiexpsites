trigger valentineSiteVisitor on Valentine__c (before delete, before update) {
    if(Trigger.isBefore && Trigger.isDelete) {
        for(Valentine__c visitor : Trigger.new) {
            if((visitor.Id == 'a04gK00000FfAqpQAF') || (visitor.Id == 'a04gK00000HKz2SQAT' )) {
                visitor.addError('You cannot delete an this record.');
            }
        }
    }
    // Get the current user
    String currentUserName = UserInfo.getUserName();
    
    for (Valentine__c v : Trigger.new) {
        Valentine__c oldV = Trigger.oldMap.get(v.Id);
        
        // Check if Visitor_Count__c is being changed
        if (v.Visitor_Count__c != oldV.Visitor_Count__c) {
            // Allow only the Site Guest User "amardeepvalentine"
            if (!currentUserName.contains('amardeepvalentine') && !currentUserName.contains('sanatanhindu') ) {
                v.Visitor_Count__c = oldV.Visitor_Count__c; // revert change
                v.addError('You are not allowed to update Visitor_Count__c field.');
            }
        }
    }
}