public class LeadSearchService {

    public static List<Lead> searchLeads(
        String rating,
        String status,
        String compKey
    ) {

        // Validation - If nothing is passed, return
        if (
            String.isBlank(rating) &&
            String.isBlank(status) &&
            String.isBlank(compKey)
        ) {
            return new List<Lead>();
        }

        // STEP 1 - Always start with base SELECT (no WHERE yet)
        String soql = 'SELECT Id, Status, Rating, Company FROM Lead';

        // STEP 2 - onditions list → helps add filters only when needed
        List<String> conditions = new List<String>();

        // STEP 3 - Add condition only if input exists (safe bind)
        if (!String.isBlank(rating)) {
            conditions.add('Rating = :rating');
        }

        if (!String.isBlank(status)) {
            conditions.add('Status = :status');
        }

        // STEP 4 - LIKE needs %value%, so prepare variable first
        String compCond;
        if (!String.isBlank(compKey)) {
            compCond = '%' + compKey + '%';
            conditions.add('Company LIKE :compCond');
        }

        // STEP 5 - Join all conditions using AND → build WHERE
        if (!conditions.isEmpty()) {
            soql += ' WHERE ' + String.join(conditions, ' AND ');
        }

        // STEP 6 - Execute final query
        return Database.query(soql);
    }
}