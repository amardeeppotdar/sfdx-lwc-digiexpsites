public class AccountPartialInsertService {

    // Context identifier (Class.Method)
    private static final String CONTEXT =
        'AccountPartialInsertService.insertAccountsWithErrorLogging';

    public static void insertAccountsWithErrorLogging(List<Account> accList) {

        // Step 0: Validation clause
        if (accList.isEmpty()) {
            return;
        }

        List<Error_Log__c> errLogList = new List<Error_Log__c>();

        // Step 1: Partial insert (no exception)
        Database.SaveResult[] srList =
            Database.insert(accList, false);

        // Step 2: Read error details from SaveResult
        for (Database.SaveResult sr : srList) {
            if (!sr.isSuccess()) {
                Database.Error err = sr.getErrors()[0];
                // Remove duplicate errror field names (if multiple)
                Set<String> errFields = new Set<String>(err.getFields());

                Error_Log__c errLog = new Error_Log__c(
                    Context__c =
                        CONTEXT + ' | Invalid Fields: ' +
                        String.join(errFields, ', '),
                    Message__c = err.getMessage(),
                    Record_Id__c = null
                );
                errLogList.add(errLog);
            }
        }

        // Step 3: Insert Error logs in one DML
        if (!errLogList.isEmpty()) {
            insert errLogList;
        }
    }
}