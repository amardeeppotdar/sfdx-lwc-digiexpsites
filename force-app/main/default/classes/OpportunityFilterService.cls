public class OpportunityFilterService {
    public static List<Opportunity> getFilteredOpportunities(
        String stage,
        Id ownerId,
        Decimal minAmount
    ) {
        // Defensive check to avoid null-related runtime issues
        if (String.isBlank(stage) || ownerId == null || minAmount == null) {
            return new List<Opportunity>();
        }
        
        // Single bulkified SOQL query
        List<Opportunity> oppList = [
            SELECT Id, StageName, OwnerId, Amount
            FROM Opportunity
            WHERE StageName = :stage
            AND OwnerId   = :ownerId
            AND Amount   >= :minAmount
        ];
        
        return oppList;
    }
}