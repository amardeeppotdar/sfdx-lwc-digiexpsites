public class PipelineHierarchyService {

    public static Map<Id, Map<Id, List<Opportunity>>> 
        buildOwnerAccountOppHierarchy(Set<Id> oppIds) {

        // Owner → Account → Opportunities
        Map<Id, Map<Id, List<Opportunity>>> userAccOppMap =
            new Map<Id, Map<Id, List<Opportunity>>>();

        // Step 1: Fetch Opportunities
        List<Opportunity> oppList = [
            SELECT Id, Name, AccountId, StageName
            FROM Opportunity
            WHERE Id IN :oppIds
        ];

        // Step 2: Collect Account Ids from Opportunities
        Set<Id> accIdSet = new Set<Id>();
        for (Opportunity opp : oppList) {
            accIdSet.add(opp.AccountId);
        }

        // Step 3: Account → Opportunities map
        Map<Id, List<Opportunity>> accOppMap =
            new Map<Id, List<Opportunity>>();

        for (Id accId : accIdSet) {
            List<Opportunity> oppAddList = new List<Opportunity>();

            for (Opportunity opp : oppList) {
                if (opp.AccountId == accId) {
                    oppAddList.add(opp);
                }
            }
            accOppMap.put(accId, oppAddList);
        }

        // Step 4: Fetch Accounts to get OwnerId
        List<Account> accList = [
            SELECT Id, Name, OwnerId
            FROM Account
            WHERE Id IN :accIdSet
        ];

        // Step 5: Build Owner → Account → Opportunities
        for (Account acc : accList) {
            if (!userAccOppMap.containsKey(acc.OwnerId)) {
                userAccOppMap.put(
                    acc.OwnerId,
                    new Map<Id, List<Opportunity>>{
                            acc.Id => accOppMap.get(acc.Id)
                                });
            }
        }

        return userAccOppMap;
    }
}