public class LeadFilterService {
    public static List<Lead> getOpenLeadsByCompanyKeyword(String keyword){
        List<Lead> ldList = [
            SELECT Company, Status, Rating, Email
            FROM Lead
            WHERE Status = 'Open - Not Contacted'
            AND Company LIKE :('%' + keyword + '%')
        ];
        return ldList;
    }
}