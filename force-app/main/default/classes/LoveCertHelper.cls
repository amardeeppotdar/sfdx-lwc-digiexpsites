public class LoveCertHelper {
    public static String getNextSequence(String mobileNumber) {
        List<Love_Promise_Certificate__c> certList = [
            SELECT Name
            FROM Love_Promise_Certificate__c
            WHERE Mobile_Number__c = :mobileNumber
            ORDER BY Name DESC
        ];
        
        String newVal;
        
        if (!certList.isEmpty() && certList[0].Name != null) {
            String suffix = certList[0].Name.right(2);
            try {
                Integer val = Integer.valueOf(suffix);
                Integer inpVal = val + 1;
                newVal = inpVal.toString();
            } catch (Exception e) {
                newVal = suffix + '1';
            }
            
            if (newVal.length() < 2) {
                newVal = '0' + newVal;
            }
        } else {
            newVal = '01'; // default for first record
        }
        
        return newVal;
    }
}