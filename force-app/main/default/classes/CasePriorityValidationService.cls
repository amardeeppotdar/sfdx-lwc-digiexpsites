public class CasePriorityValidationService {
    // Custom exception thrown when an invalid Case priority
    public class InvalidCasePriorityException Extends Exception{}
    //Method
    public static void validateCases(List<Case> csList) {
        
        if (csList == null || csList.isEmpty()) {
            return;
        }
        
        // Collect Account Ids from Cases
        Set<Id> accountIds = new Set<Id>();
        for (Case cs : csList) {
            if (cs.AccountId != null) {
                accountIds.add(cs.AccountId);
            }
        }
        
        if (accountIds.isEmpty()) {
            return;
        }
        
        // Query only Premium Accounts
        Map<Id, Account> premiumAccountMap = new Map<Id, Account>(
            [
                SELECT Id, Name, Type
                FROM Account
                WHERE Id IN :accountIds
                AND Type = 'Premium'
            ]
        );
        
        // Validate Case Priority
        for (Case cs : csList) {
            if (
                cs.AccountId != null &&
                premiumAccountMap.containsKey(cs.AccountId) &&
                cs.Priority == 'Low'
            ) {
                throw new InvalidCasePriorityException(
                    premiumAccountMap.get(cs.AccountId).Name +
                    ' is a Premium customer. Case priority should not be Low.'
                );
            }
        }
    }
}