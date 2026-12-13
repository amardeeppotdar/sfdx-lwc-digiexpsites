public class OpportunityProbabilityService {
    public static void applyStageBasedProbability(Set<Id> oppIdSet) {
		//Rules in Map
        Map<String, Integer> rules = new Map<String, Integer>{
            'Prospecting'   => 10,
            'Qualification' => 20,
            'Closed Won'    => 100
        };

        //Query opportunities
        List<Opportunity> oppList = [
            SELECT Id, StageName, Probability
            FROM Opportunity
            WHERE Id IN :oppIdSet
        ];

        //Apply rules
        for (Opportunity opp : oppList) {
            if (rules.containsKey(opp.StageName)) {
                opp.Probability = rules.get(opp.StageName);
            }
        }

        //Update once
        if (!oppList.isEmpty()) {
            update oppList;
        }
    }
}