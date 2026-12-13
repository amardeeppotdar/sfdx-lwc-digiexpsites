public class SubscriptionValidationService {

    /* ============================================================
     * Custom Exception
     * ============================================================ */
    public class SubscriptionValidationException extends Exception {}

    /* ============================================================
     * Wrapper to hold validation result per Subscription
     * ============================================================ */
    public class ValidateResult {
        public Id subId;
        public Boolean isValid;
        public Boolean isStatusValid;
        public Boolean isDateValid;
        public Boolean isAccountValid;
        public Integer subAccCount;
    }

    /**
     * Entry method
     * Validates Subscriptions and returns per-Account validation result
     */
    public static Map<Id, ValidateResult> validateSubscriptions(
        List<Subscription__c> subList
    ) {

        // Guard clause
        if (subList == null || subList.isEmpty()) {
            return new Map<Id, ValidateResult>();
        }

        /* ------------------------------------------------------------
         * Step 1: Get existing Active Subscription count per Account
         * ------------------------------------------------------------ */
        Map<Id, Integer> accToSubscriptionCountMap =
            getAccountsCount(subList);

        /* ------------------------------------------------------------
         * Step 2: Validate incoming Subscriptions
         * ------------------------------------------------------------ */
        Map<Id, ValidateResult> validResults =
            new Map<Id, ValidateResult>();

        for (Subscription__c sub : subList) {

            // Skip non-active subscriptions
            if (!isStatusValid(sub.Status__c)) {
                continue;
            }

            // Existing count (0 if not present)
            Integer count =
                accToSubscriptionCountMap.containsKey(sub.Account__c)
                ? accToSubscriptionCountMap.get(sub.Account__c)
                : 0;

            // Increment count to include current record
            count++;
            accToSubscriptionCountMap.put(sub.Account__c, count);

            // Build validation result
            ValidateResult result = new ValidateResult();
            result.subId = sub.Id;
            result.isStatusValid = true;
            result.isDateValid = isDateValid(sub.Start_Date__c);
            result.isAccountValid = (count < 2);
            result.subAccCount = count;

            result.isValid =
                result.isStatusValid &&
                result.isDateValid &&
                result.isAccountValid;

            validResults.put(sub.Account__c, result);

            // Collect and throw errors (if any)
            collectErrors(sub.Account__c, sub.Name, result);
        }

        return validResults;
    }

    /* ============================================================
     * Helper Methods
     * ============================================================ */

    // Status validation
    private static Boolean isStatusValid(String status) {
        return (status != null && status == 'Active');
    }

    // Start Date validation
    private static Boolean isDateValid(Date dt) {
        return (dt != null);
    }

    /**
     * Fetch existing ACTIVE subscription count per Account
     */
    private static Map<Id, Integer> getAccountsCount(
        List<Subscription__c> subList
    ) {

        Set<Id> accIdSet = new Set<Id>();
        for (Subscription__c sub : subList) {
            if (sub.Account__c != null) {
                accIdSet.add(sub.Account__c);
            }
        }

        Map<Id, Integer> accToSubscriptionCountMap =
            new Map<Id, Integer>();
        AggregateResult[] agrList = [
            SELECT Account__c accId, COUNT(Id) subNum
            FROM Subscription__c
            WHERE Status__c = 'Active'
            AND Account__c IN :accIdSet
            GROUP BY Account__c
            ];
        if (!accIdSet.isEmpty()) {
            for (AggregateResult ar : agrList) {
                accToSubscriptionCountMap.put(
                    (Id) ar.get('accId'),
                    (Integer) ar.get('subNum')
                );
            }
        }

        return accToSubscriptionCountMap;
    }

    /**
     * Builds error messages and throws exception if validation fails
     */
    private static void collectErrors(
        Id accountId,
        String subName,
        ValidateResult result
    ) {

        List<String> errors = new List<String>();

        // Rule 1: One Active Subscription per Account
        if (!result.isAccountValid) {
            errors.add(
                'Account ' + accountId +
                ' cannot have more than one Active Subscription.'
            );
        }

        // Rule 2: Active subscription must have Start Date
        if (!result.isDateValid) {
            errors.add(
                'Start Date is required for Active Subscription: ' +
                subName + ' (Account: ' + accountId + ')'
            );
        }

        // Throw combined exception
        if (!errors.isEmpty()) {
            throw new SubscriptionValidationException(
                String.join(errors, ' AND ')
            );
        }
    }
}