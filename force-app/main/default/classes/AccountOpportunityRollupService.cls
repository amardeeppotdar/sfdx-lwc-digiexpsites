public class AccountOpportunityRollupService {

    public static void updateOpportunityRollups(Set<Id> accIdSet) {

        // Step 0: Validate input
        if (accIdSet == null || accIdSet.isEmpty()) {
            return;
        }

        // Step 1: Fetch Accounts to update
        List<Account> accList = [
            SELECT Id, Total_Open_Amount__c, Total_Closed_Won_Amount__c
            FROM Account
            WHERE Id IN :accIdSet
        ];

        // Step 2: Aggregate open Opportunity amounts
        List<AggregateResult> totalOpenAgr = [
            SELECT AccountId acctId, SUM(Amount) totalAmt
            FROM Opportunity
            WHERE AccountId IN :accIdSet
            AND StageName NOT IN ('Closed Won', 'Closed Lost')
            GROUP BY AccountId
        ];

        // Step 3: Aggregate Closed Won Opportunity amounts
        List<AggregateResult> totalWonAgr = [
            SELECT AccountId acctId, SUM(Amount) totalAmt
            FROM Opportunity
            WHERE AccountId IN :accIdSet
            AND StageName = 'Closed Won'
            GROUP BY AccountId
        ];

        // Step 4: Convert aggregates to maps
        Map<Id, Decimal> totalOpenMap = new Map<Id, Decimal>();
        Map<Id, Decimal> totalWonMap  = new Map<Id, Decimal>();

        for (AggregateResult ar : totalOpenAgr) {
            totalOpenMap.put(
                (Id) ar.get('acctId'),
                (Decimal) ar.get('totalAmt')
            );
        }

        for (AggregateResult ar : totalWonAgr) {
            totalWonMap.put(
                (Id) ar.get('acctId'),
                (Decimal) ar.get('totalAmt')
            );
        }

        // Step 5: Apply rollups to Accounts
        for (Account acc : accList) {
            acc.Total_Open_Amount__c =
                totalOpenMap.containsKey(acc.Id) ? totalOpenMap.get(acc.Id) : 0;

            acc.Total_Closed_Won_Amount__c =
                totalWonMap.containsKey(acc.Id) ? totalWonMap.get(acc.Id) : 0;
        }

        // Step 6: Update Accounts
        if (!accList.isEmpty()) {
            update accList;
        }
    }
}