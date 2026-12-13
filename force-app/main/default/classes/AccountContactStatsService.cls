public class AccountContactStatsService {
    public static Map<Id, Integer> getContactCountByAccount(Set<Id> accountIds) {
        // Initialize result map
        Map<Id, Integer> accContactCountMap = new Map<Id, Integer>();

        // Validate input to avoid unnecessary SOQL execution
        if (accountIds == null || accountIds.isEmpty()) {
            return accContactCountMap;
        }

        // Aggregate query to count Contacts grouped by AccountId
        List<AggregateResult> accContactCountAgr = [
            SELECT AccountId actId, COUNT(Id) conCount
            FROM Contact
            WHERE AccountId IN :accountIds
            GROUP BY AccountId
        ];

        List<Account> acclist = [
            Select Id, Industry
            From Account
            Where Id IN : accountIds
        ];
        
        // Populate result map from aggregate results
        for (AggregateResult ag : accContactCountAgr) {
            accContactCountMap.put(
                (Id) ag.get('actId'),
                (Integer) ag.get('conCount')
            );
        }
        
        for(Account acc:acclist){
            if(!accContactCountMap.containsKey(acc.Id)){
                accContactCountMap.put(acc.Id,0);
            }
        }
        return accContactCountMap;
    }
}