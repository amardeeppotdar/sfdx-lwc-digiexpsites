public class ContactComplianceService {

    // Custom exception for compliance failures
    public class ContactComplianceException extends Exception {}

    public static List<Contact> validateContacts(List<Contact> conList) {

        // Step 0: Validation clause
        if (conList.isEmpty()) {
            return new List<Contact>();
        }

        // Step 1: Collect Account Ids from Contacts
        Set<Id> accIdSet = new Set<Id>();
        for (Contact con : conList) {
            if (con.AccountId != null) {
                accIdSet.add(con.AccountId);
            } else {
                throw new ContactComplianceException(
                    'Contact has no Account. Name: ' + con.FirstName +
                    ', Contact Id: ' + con.Id
                );
            }
        }

        // Step 2: Fetch Accounts for validation
        List<Account> accList = [
            SELECT Id, Name, Active__c, Region__c
            FROM Account
            WHERE Id IN :accIdSet
        ];
		
        // Step 3: Validate Account compliance rules
        for (Account acc : accList) {
            if (acc.Active__c == 'No') {
                throw new ContactComplianceException(
                    'Inactive Account: ' + acc.Name +
                    ', Account Id: ' + acc.Id
                );
            }

            if (acc.Region__c == null) {
                throw new ContactComplianceException(
                    'Region not specified for Account: ' + acc.Name +
                    ', Account Id: ' + acc.Id
                );
            }
        }

        // Step 4: All validations passed
        return conList;
    }
}