public with sharing class ContactMergeService {
    public static void mergeByEmail(String email) {
        // STEP 1: Validate input
        if (String.isBlank(email)) {
            return;
        }

        // STEP 2: CRUD + FLS checks (BEFORE QUERY)
        if (!Schema.sObjectType.Contact.isAccessible() ||
            !Schema.sObjectType.Contact.isMergeable()) {
            return;
        }

        // STEP 3: Query contacts (max 3)
        List<Contact> conList = [
            SELECT Id, Email
            FROM Contact
            WHERE Email = :email
            ORDER BY CreatedDate ASC
            LIMIT 3
        ];

        // STEP 4: Need at least 2 records
        if (conList.size() < 2) {
            return;
        }

        // STEP 5: Master record
        Contact masterContact = conList.remove(0);

        // STEP 6: Merge duplicates
        try {
            Database.merge(masterContact, conList);
        } catch (DmlException e) {
            System.debug('Merge failed: ' + e.getMessage());
        }
    }
}