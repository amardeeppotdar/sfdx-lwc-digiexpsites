public class CaseReassignmentService {
    //Custom Exception
    public class UserNotFoundException Extends Exception{}
    //Method
    public static void reassignCasesToUser(Set<Id> caseIds, String username){
        //List of Cases for given set of Ids
        List<Case> caseList = [
            Select Id, Subject, OwnerId
            From Case
            Where Id IN :caseIds 
        ];
        
        //List of 1 User for given username
        List<User> usrList = [
            Select Id, Username
            From User
            Where Username =:username
            Limit 1
        ];
        //Throw Error if User not found
        if(usrList.isEmpty()){
            throw new UserNotFoundException('User not found: ' + username);
        }
        
        //If user found, Assign case to given New User
        if(!caseList.isEmpty() && !usrList.isEmpty()){
            For(Case cs : caseList){
                cs.OwnerId = usrList[0].Id;
            }
            Update caseList;
        }
    }
}