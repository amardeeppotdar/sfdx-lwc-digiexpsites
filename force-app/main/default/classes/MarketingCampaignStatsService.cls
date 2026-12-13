public class MarketingCampaignStatsService {
    public static void updateLeadCount(Set<Id> campaignIds) {

        // Validate input
        if (campaignIds == null || campaignIds.isEmpty()) {
            return;
        }

        // Map to store Campaign Id → Lead count
        Map<Id, Integer> countMap = new Map<Id, Integer>();

        // Aggregate query to count Leads per Marketing Campaign
        /* AggregateResult[] clAgrList = [
                SELECT Marketing_Campaign__r.Id mcId,
                Count(Lead__c) ldCount
                FROM Campaign_Lead__c
                WHERE Marketing_Campaign__r.Id IN :campaignIds
                GROUP BY Marketing_Campaign__r.Id
            ];
		*/
        List<AggregateResult> clAgrList = [
            SELECT Marketing_Campaign__c mcId,
                   COUNT(Lead__c) ldCount
            FROM Campaign_Lead__c
            WHERE Marketing_Campaign__c IN :campaignIds
            GROUP BY Marketing_Campaign__c
        ];

        // Populate count map from aggregate results
        for (AggregateResult clAgr : clAgrList) {
            countMap.put(
                (Id) clAgr.get('mcId'),
                (Integer) clAgr.get('ldCount')
            );
        }

        // Prepare Marketing Campaign records for update
        List<Marketing_Campaign__c> mcList = new List<Marketing_Campaign__c>();

        for (Id campaignId : campaignIds) {

            // Update count to 0 if no related Leads exist
            Marketing_Campaign__c mc = new Marketing_Campaign__c(
                Id = campaignId,
                Lead_Count__c = countMap.containsKey(campaignId)
                    ? countMap.get(campaignId)
                    : 0
            );

            mcList.add(mc);
        }

        // Perform DML only when records exist
        if (!mcList.isEmpty()) {
            update mcList;
        }
    }
}