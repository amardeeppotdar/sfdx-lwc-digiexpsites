public class AccountCloneService {

    public static void cloneAccountsWithContacts(Set<Id> accountIds) {

         /* --------------------------------------------------------
         * STEP 0: Configure DML options
         * Key Note:
         * - allowSave = true → bypass duplicate rules
         * - runAsCurrentUser → enforce current user's sharing rules
         * -------------------------------------------------------- */
        Database.DMLOptions dmlOpts = new Database.DMLOptions();
        dmlOpts.DuplicateRuleHeader.allowSave = true;
        dmlOpts.DuplicateRuleHeader.runAsCurrentUser = true;

        // Step 1: Query Only fields required to clone Accounts  
        List<Account> accList = [
            SELECT Id, Name, Phone, Industry
            FROM Account
            WHERE Id IN :accountIds
        ];

        // Step 2: Clone Accounts & Map old Account Id → new Account record
        Map<Id, Account> accNewMap = new Map<Id, Account>();
        List<Account> accNewList = new List<Account>();

        for (Account acc : accList) {
            Account accNew = new Account(
                Name     = acc.Name + ' clone',
                Phone    = acc.Phone,
                Industry = acc.Industry
            );
            accNewList.add(accNew);
            accNewMap.put(acc.Id, accNew);
        }
		/*Insert cloned Accounts
         * Key Note:
         * - Must insert Accounts before cloning Contacts
         * - This generates Ids for new Account records
         */
        if (!accNewList.isEmpty()) {
            Database.insert(accNewList, dmlOpts);
        }

        // Step 3: Query Contacts related to old Accounts
        List<Contact> conList = [
            SELECT Id, FirstName, LastName, Email, AccountId
            FROM Contact
            WHERE AccountId IN :accountIds
        ];

        // Step 4: Clone Contacts using new Account Ids
        List<Contact> conNewList = new List<Contact>();

        for (Contact con : conList) {
            Account accNew = accNewMap.get(con.AccountId);
            if (accNew != null) {
                conNewList.add(new Contact(
                    FirstName = con.FirstName + ' clone',
                    LastName  = con.LastName,
                    Email     = con.Email,
                    AccountId = accNew.Id
                ));
            }
        }
		//Insert cloned Contacts
        if (!conNewList.isEmpty()) {
            Database.insert(conNewList, dmlOpts);
        }
    }
}