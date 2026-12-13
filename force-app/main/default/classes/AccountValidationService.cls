public class AccountValidationService {
    // Custom Exception declared inside the class
    public class LowRevenueException extends Exception {
    }
    public static void insertValidatedAccounts(List<Account> accList){
        for(Account acc : accList){
            if(acc.AnnualRevenue < 50000){
                throw new LowRevenueException(
                'Annual Revenue is too low. Minimum Annual Revenue required is 50,000 as per policy...'
                );
            }
        }
    }
}