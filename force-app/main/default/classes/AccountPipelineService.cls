public class AccountPipelineService {

    // Wrapper class to hold Account + Pipeline info
    public class AccountPipelineInfo {
        public Id acctId;                  // Account Id
        public String accountName;          // Account Name
        public Decimal totalOpenAmount;     // Sum of open opportunity amounts
    }

    // Method to fetch pipeline information for given Account Ids
    public static List<AccountPipelineInfo> getAccountPipelineInfo(Set<Id> accIds){

        // Final response list
        List<AccountPipelineInfo> rapData = new List<AccountPipelineInfo>();

        if(accIds == null || accIds.isEmpty()){
            return rapData;
        }

        /* -----------------------------
           STEP 1: Aggregate Opportunity Amounts per Account
        ------------------------------ */
        AggregateResult[] agrList = [
            SELECT AccountId actId, SUM(Amount) totalAmt
            FROM Opportunity
            WHERE StageName NOT IN ('Closed Won', 'Closed Lost')
            AND AccountId IN :accIds
            GROUP BY AccountId
        ];

        // Map<AccountId, Total Open Amount>
        Map<Id, Decimal> agrMap = new Map<Id, Decimal>();
        for(AggregateResult ag : agrList){
            agrMap.put(
                (Id) ag.get('actId'),
                (Decimal) ag.get('totalAmt')
            );
        }
        
        //Validation
        if(agrMap.isEmpty()){
            return rapData;
        }

        /* -----------------------------
           STEP 2: Query Account Names
        ------------------------------ */
        Map<Id, Account> accMap = new Map<Id, Account>([
            SELECT Id, Name
            FROM Account
            WHERE Id IN :agrMap.keySet()
        ]);

        /* -----------------------------
           STEP 3: Build Wrapper Response
        ------------------------------ */
        for(Id accId : agrMap.keySet()){
            AccountPipelineInfo info = new AccountPipelineInfo();
            info.acctId = accId;
            info.accountName = accMap.get(accId).Name;
            info.totalOpenAmount = agrMap.get(accId);

            rapData.add(info);
        }
        return rapData;
    }
}