public class OpportunityAnalyticsService {
    public static Decimal getTotalAmountByStage(String stageName){
 /*     List<Opportunity> oppList = [
            Select Name, Amount, StageName
            From Opportunity
            Where StageName
            Like :stageName
        ];
        Decimal stageAmt = 0;
        
        For(Opportunity opp : oppList){
            stageAmt = stageAmt + opp.Amount;
        }
        Return stageAmt;
*/        

        //AggregateResult is a special Apex type used for aggregate SOQL
        //Aggregate queries do not return sObjects
        //They return AggregateResult rows
        //SUM() is an aggregate function
        //totalAmount is a column alias Used to retrieve the value from AggregateResult
        
        AggregateResult[] results = [
            Select SUM(Amount) totalAmount
            From Opportunity
            Where StageName
            Like :stageName
        ];
        Decimal stageAmount = 0;
        //Even if 100 records match, result is: results.size() = 1
        //Below line is syntax for output
        stageAmount =(Decimal) results[0].get('totalAmount');
        Return stageAmount;
    }
}