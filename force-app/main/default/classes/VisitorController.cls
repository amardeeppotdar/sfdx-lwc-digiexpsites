public without sharing class VisitorController {
    @AuraEnabled(cacheable=false)
    public static Integer getVisitorCount(String id) {
        Valentine__c visitor = [SELECT Id, Visitor_Count__c FROM Valentine__c WHERE Id=:id];
        visitor.Visitor_Count__c += 1;
        update visitor;
        return Integer.valueOf(visitor.Visitor_Count__c); // explicit conversion
    }
}