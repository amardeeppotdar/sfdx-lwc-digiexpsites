public class PaginationUtil {
    /* =====================================================
     * METHOD 1 : Using Basic SOQL Pagination 
     * (OFFSET LIMIT 2000)
     * =====================================================
*/
    public static List<Account> getAccountPage(
        Integer pageSize,
        Integer pageNumber
    ) {
        
        // Step 0: Validation clause
        if (pageSize <= 0 || pageNumber <= 0) {
            return new List<Account>();
        }
        
        // Step 1: Calculate OFFSET
        // Page 1 → offset 0
        // Page 2 → offset pageSize
        Integer offsetVal = (pageNumber - 1) * pageSize;
        
        // Step 2: Fetch sorted page of Accounts
        return [
            SELECT Id, Name, Industry
            FROM Account
            ORDER BY Name
            LIMIT :pageSize
            OFFSET :offsetVal
        ];
    }
    
    /* =====================================================
     * METHOD 2 : Using Wrapper class with OFFSET (LIMIT 2000)
     * =====================================================
*/
    // Wrapper class to return page data + total count
    public class PageResult {
        public List<Account> records;   // Current page records
        public Integer totalCount;      // Total records in system
    }
    
    public static PageResult getAccountPageWithCount(
        Integer pageSize,
        Integer pageNumber
    ) {
        // Step 0: Validation clause
        if (pageSize <= 0 || pageNumber <= 0) {
            return new PageResult();
        }
        
        // Step 1: Calculate OFFSET
        Integer offsetVal = (pageNumber - 1) * pageSize;
        PageResult result = new PageResult();
        
        // Step 2: Fetch page records (sorted)
        result.records = [
            SELECT Id, Name, Industry
            FROM Account
            ORDER BY Name
            LIMIT :pageSize
            OFFSET :offsetVal
        ];
        
        // Step 3: Fetch total record count
        result.totalCount = [
            SELECT COUNT()
            FROM Account
        ];
        
        return result;
    }
    
    /* =====================================================
     * METHOD 3 : Using Wrapper Class Keyset Pagination
     * Using Wrapper class Keyset Without using OFFSET.
     * THIS IS A BEST PRACTICE, IT HAS NO LIMIT
     * Keyset pagination uses the last record’s sort fields 
     * as a cursor, avoiding OFFSET 2000 limits and providing 
     * better performance on large datasets.
     * =====================================================
*/
    // Wrapper class for keyset pagination
    public class PageResultKeys {
        public List<Account> records;      // Current page data
        public Datetime lastCreatedDate;   // last CreatedDate
        public Id lastSeenId;              // last record Id
    }
    
    public static PageResultKeys getAccountPageWithKeyset(
        Integer pageSize,
        Datetime lastCreatedDate,
        Id lastSeenId
    ) {
        // Step 0: Validation
        if (pageSize <= 0) {
            return new PageResultKeys();
        }
        
        PageResultKeys result = new PageResultKeys();
        result.records = new List<Account>();
        
        // Step 1: First page
        if (lastCreatedDate == null) {
            
            result.records = [
                SELECT Id, Name, Industry, CreatedDate
                FROM Account
                ORDER BY CreatedDate, Id
                LIMIT :pageSize
            ];
        } 
        // Step 2: Next pages
        else {
            result.records = [
                SELECT Id, Name, Industry, CreatedDate
                FROM Account
                WHERE
                (CreatedDate > :lastCreatedDate)
                OR (CreatedDate = :lastCreatedDate AND Id > :lastSeenId)
                ORDER BY CreatedDate, Id
                LIMIT :pageSize
            ];
        }
        
        // Step 3: Update cursor from last record
        if (!result.records.isEmpty()) {
            Account lastAcc =
                result.records[result.records.size() - 1];
            result.lastCreatedDate = lastAcc.CreatedDate;
            result.lastSeenId = lastAcc.Id;
        }
        return result;
    }
    /* =====================================================
     * METHOD 4 : Using Wrapper class with 
     * Encapsulation + Private Helper Method (NO LIMIT)
     * =====================================================
*/
    /* STRUCTURE OVERVIEW
AccountPaginationService   (Top-level class)
│
├── PageResultCapsule      (Encapsulation: data holder)
│
├── getEncapsulatedAccountPage()   (Public API)
│
└── fetchAccounts()        (Private helper method)
*/
    /* -----------------------------------------------------
     * STEP 1: STEP 1: Wrapper class → Encapsulation 
     * -----------------------------------------------------
     * Purpose:
     * - Hold pagination data
     * - Protect internal state
     * - Allow READ-ONLY access
*/
    public class PageResultCapsule {
        
        // PRIVATE variables (Encapsulation)
        // No external code can touch these directly
        private List<Account> results;
        private Id lastSeenId;
        
        // Constructor ensures safe initialization
        public PageResultCapsule() {
            results = new List<Account>();
        }
        
        // Public GETTER
        // Caller can READ data, not MODIFY it
        public List<Account> getResult() {
            return results;
        }
        
        public Id getLastSeenId() {
            return lastSeenId;
        }
        
        // PRIVATE SETTER
        // Only THIS class can update internal state
        private void setResult(List<Account> accList) {
            
            // Store records
            results = accList;
            
            // Automatically calculate pagination key
            // Caller NEVER sets this manually
            if (!accList.isEmpty()) {
                lastSeenId = accList[accList.size() - 1].Id;
            }
        }
    }
    
    /* -----------------------------------------------------
     * STEP 2: Public Service Method → API
     * -----------------------------------------------------
     * This is the ONLY method the outside world sees.
     * 
     * Caller:
     * - Does NOT know pagination logic
     * - Just calls method and reads data
*/
    public static PageResultCapsule getEncapsulatedAccountPage(
        Integer pageSize,
        Id lastSeenId
    ) {
        
        // 1. Create empty capsule (safe container)
        PageResultCapsule capsule = new PageResultCapsule();
        
        // 2. Ask helper method to fetch data
        // SOQL is completely hidden
        List<Account> accList =
            fetchAccounts(pageSize, lastSeenId);
        
        // 3. Store data using encapsulated write
        // lastSeenId is calculated internally
        capsule.setResult(accList);
        
        // 4. Return safe, read-only object
        return capsule;
    }
    
    /* -----------------------------------------------------
     * STEP 3: Private Helper Method → Hidden Logic
     * -----------------------------------------------------
     * Purpose:
     * - Contains ONLY database logic
     * - Not visible outside this class
     * - Can be changed without breaking callers
*/
    private static List<Account> fetchAccounts(
        Integer pageSize,
        Id lastSeenId
    ) {
        
        // FIRST PAGE
        if (lastSeenId == null) {
            return [
                SELECT Id, Name, Industry
                FROM Account
                ORDER BY Id
                LIMIT :pageSize
            ];
        }
        
        // NEXT PAGES (Keyset pagination)
        return [
            SELECT Id, Name, Industry
            FROM Account
            WHERE Id > :lastSeenId
            ORDER BY Id
            LIMIT :pageSize
        ];
    }
}