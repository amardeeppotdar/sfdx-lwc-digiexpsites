public class AccountContactCreator {
    //Wrapper Class to store all information from excel sheet
    public class AccountContactWrapper{
        public string accountName;
        public string phone;
        public string industry;
        public string firstName;
        public string lastName;
        public string email;
    } 
    //Method to Add Account with related contact
    public static void createAccountsWithContacts(List<AccountContactWrapper> inpList){
        //Validation
        If(inpList.isEmpty()){
            return;
        }
        //Extract account details from wrapper and insert
        List<Account> accList = new List<Account>();
        for(AccountContactWrapper acWrap : inpList){
            Account acc = new Account(
            	Name = acWrap.accountName,
                Phone = acWrap.phone,
                Industry = acWrap.industry
            );
            accList.add(acc);
        }
        insert accList;
        
        //Extract account related contact details from wrapper and insert
        List<Contact> conList = new List<Contact>();
        for(integer i=0; i<inpList.size(); i++){
            AccountContactWrapper acWrap = inpList[i];
            Contact con = new Contact(
                FirstName = acWrap.firstName,
                LastName = acWrap.lastName,
                Email = acWrap.email,
                AccountId = accList[i].Id
            );
            conList.add(con);
        }
        insert conList;
    }
}