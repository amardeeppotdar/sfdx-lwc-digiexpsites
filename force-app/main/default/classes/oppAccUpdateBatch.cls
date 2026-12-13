/**
 * Batch class to update Account fields when
 * related Opportunities are marked as Closed Won.
 *
 * Responsibilities:
 *  - Receive Account Ids from Queueable or Scheduler
 *  - Update Last Won Date
 *  - Ensure one-time update using Is_Updated__c flag
 */
public class oppAccUpdateBatch implements Database.Batchable<SObject> {

    // Account Ids that need processing
    private Set<Id> accIds;

    /**
     * Constructor
     * Receives filtered Account Ids from caller
     */
    public oppAccUpdateBatch(Set<Id> accIds) {
        this.accIds = accIds;
    }

    /**
     * Start method
     * Queries only relevant Accounts in a governor-safe way
     */
    public Database.QueryLocator start(Database.BatchableContext bc) {

        return Database.getQueryLocator([
            SELECT Id,
                   Last_Won_Date__c,
                   Is_Updated__c
            FROM Account
            WHERE Id IN :accIds
            AND Is_Updated__c = false
        ]);
    }

    /**
     * Execute method
     * Processes records in chunks (scope)
     */
    public void execute(Database.BatchableContext bc, List<SObject> scope) {

        // Cast scope to Account list
        List<Account> accList = (List<Account>) scope;

        if (!accList.isEmpty()) {

            for (Account acc : accList) {
                acc.Last_Won_Date__c = System.today();
                acc.Is_Updated__c   = true;
            }

            // Single DML for bulk safety
            update accList;
        }
    }

    /**
     * Finish method
     * Executes once after all batches complete
     */
    public void finish(Database.BatchableContext bc) {
        System.debug('OppAccUpdateBatch execution completed.');
    }
}