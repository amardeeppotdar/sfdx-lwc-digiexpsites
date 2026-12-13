public class ErrorLogUtil {

    /**
     * Logs errors in a custom object
     * Keynote: Use from catch blocks only
     */
    public static void logError(
        String message,
        String context,
        Id recordId
    ) {

        // Step 1: Create error log record
        Error_Log__c errLog = new Error_Log__c(
            Context__c   = context,
            Message__c   = message,
            Record_Id__c = recordId
        );

        // Step 2: Insert Error Log for future analysis
        insert errLog;
    }
}