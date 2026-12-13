public class LeadScoringService {

    // ==========================================
    // INNER CLASS : Encapsulates scoring logic
    // ==========================================
    public class ScoreBoard {

        // Holds calculated score
        private Integer score;

        // Constructor
        private ScoreBoard() {
            this.score = 0;
        }

        // Read-only access to score
        public Integer getScore() {
            return score;
        }

        // Calculates score based on inputs
        private void setScore(String rating, Boolean hasEmail, Boolean hasPhone) {

            Integer marks = 0;

            // Rating-based scoring
            marks =
                (rating == 'Hot')  ? marks + 50 :
                (rating == 'Warm') ? marks + 20 :
                (rating == 'Cold') ? marks + 0  :
                marks;

            // Contact completeness bonus
            if (hasEmail) {
                marks += 10;
            }
            if (hasPhone) {
                marks += 10;
            }

            this.score = marks;
        }
    }

    // ==========================================
    // PUBLIC METHOD : Orchestrates recalculation
    // ==========================================
    public static void recalculateLeadScores(Set<Id> leadIds) {

        // Guard clause
        if (leadIds.isEmpty()) {
            return;
        }

        List<Lead> ldList = fetchLeads(leadIds);
        Map<Id, Integer> ldUpdateMap = new Map<Id, Integer>();

        for (Lead ld : ldList) {

            // Create fresh ScoreBoard per Lead
            ScoreBoard sb = new ScoreBoard();

            Boolean hasEmail = !String.isBlank(ld.Email);
            Boolean hasPhone = !String.isBlank(ld.Phone);

            sb.setScore(ld.Rating, hasEmail, hasPhone);

            ldUpdateMap.put(ld.Id, sb.getScore());
        }

        updateLeadWithScore(ldUpdateMap);
    }

    // ==========================================
    // DATA FETCH
    // ==========================================
    private static List<Lead> fetchLeads(Set<Id> ldIds) {

        return [
            SELECT Id, Rating, Email, Phone
            FROM Lead
            WHERE Id IN :ldIds
        ];
    }

    // ==========================================
    // DATA UPDATE
    // ==========================================
    private static void updateLeadWithScore(Map<Id, Integer> ldUpMap) {

        if (ldUpMap.isEmpty()) {
            return;
        }

        List<Lead> ldUpdateList = new List<Lead>();

        for (Id leadId : ldUpMap.keySet()) {
            ldUpdateList.add(new Lead(
                Id = leadId,
                Lead_Score__c = ldUpMap.get(leadId)
            ));
        }

        update ldUpdateList;
    }
}