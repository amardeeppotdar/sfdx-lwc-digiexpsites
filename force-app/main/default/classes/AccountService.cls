public class AccountService {
    public static void setAccountRating(List<Account> accList){
        if(accList.isEmpty()){
            return;
        }
        for(Account acc: accList){
            if(String.isBlank(acc.Rating)){
                acc.Rating = 'Warm';
            }
        }
    }
}