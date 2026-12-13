public class AccountPhoneUpdater {
    public static void updateAccountPhones(Map<String, String> nameToPhone){
        List<Account> accList = [Select Name, Phone From Account Where Name IN:nameToPhone.keySet()];
        for(Account acc : accList){
            acc.phone = nameToPhone.get(acc.Name);
        }
        update accList;
    }
}