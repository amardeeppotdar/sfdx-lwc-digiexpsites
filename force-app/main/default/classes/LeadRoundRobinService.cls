public class LeadRoundRobinService {

    /**
     * @param ldList List of Leads to assign
     * @param u1     First User Id
     * @param u2     Second User Id
     * 
     * METHOD (1) Round-robin assignment using index + Math.mod
     * Best when number of owners is dynamic (scalable approach)
     */
    public static void assignOwnersRoundRobin(
        List<Lead> ldList,
        Id u1,
        Id u2
    ) {
        if (ldList == null || ldList.isEmpty()) {
            return;
        }

        // List of owners participating in round-robin
        List<Id> userIdList = new List<Id>{ u1, u2 };

        // Assign owners using modulo logic
        for (Integer i = 0; i < ldList.size(); i++) {
            ldList[i].OwnerId = userIdList[Math.mod(i, userIdList.size())];
        }
    }

    /**
     * METHOD (2) Round-robin assignment using boolean toggle
     * Simple and readable for exactly two users
     */
    public static void assignOwnersRoundRobin2(
        List<Lead> ldList,
        Id u1,
        Id u2
    ) {
        if (ldList == null || ldList.isEmpty()) {
            return;
        }

        Boolean assignFirst = true;

        for (Lead ld : ldList) {
            ld.OwnerId = assignFirst ? u1 : u2;
            assignFirst = !assignFirst;
        }
    }

    /**
     * METHOD (3) Round-robin assignment using ternary operator
     * Most concise approach for two users
     */
    public static void assignOwnersRoundRobin3(
        List<Lead> ldList,
        Id u1,
        Id u2
    ) {
        if (ldList == null || ldList.isEmpty()) {
            return;
        }

        Boolean toggle = true;

        for (Lead ld : ldList) {
            ld.OwnerId = toggle ? u1 : u2;
            toggle = !toggle;
        }
    }
}