global with sharing class AccountSOAP {
    global class AccountSOAPRequest {
        webservice String name;
        webservice String industry;
        webservice String phone;
    }
    
    global class AccountSOAPResponse {
        webservice String accountId {get; set;}
        webservice String message{get; set;}
    }

    webservice static AccountSOAPResponse getAccount(String accountId) {
        AccountSOAPResponse response = new AccountSOAPResponse();
        try {
            Account acc = [SELECT Id, Name, Industry, Phone FROM Account WHERE Id = :accountId LIMIT 1];
            response.accountId = acc.Id;
            response.message = 'Account found: ' + acc.Name + ', Industry: ' + acc.Industry + ', Phone: ' + acc.Phone;
        } catch (Exception e) {
            response.message = 'Error retrieving account: ' + e.getMessage();
        }
        return response;
    }
    webservice static AccountSOAPResponse createAccount(AccountSOAPRequest request) {
        AccountSOAPResponse response = new AccountSOAPResponse();
        try {
            Account acc = new Account(
                Name = request.name,
            Industry = request.industry,
            Phone = request.phone
                );
            insert acc;
            response.accountId = acc.Id;
            response.message = 'Account created successfully.';
        } catch (Exception e) {
            response.message = 'Error creating account: ' + e.getMessage();
        }
        return response;
    }

    webservice static AccountSOAPResponse deleteAccount(String accountId) {
        AccountSOAPResponse response = new AccountSOAPResponse();
        try{
            Account acc = [SELECT Id FROM Account WHERE Id = :accountId LIMIT 1];
            delete acc;
            response.accountId = accountId;
            response.message = 'Account deleted with ID: ' + accountId;
        } catch (Exception e){
            response.message = 'Error deleting account: ' + e.getMessage();
        }
        return response;
    }

    WebService static List<AccountSOAPResponse> searchAccounts(String name, String industry) {
        List<AccountSOAPResponse> responses = new List<AccountSOAPResponse>();
        try {
            String soql = 'SELECT Id, Name, Industry FROM Account';
            List<String> conditions = new List<String>();
            
            if (!String.isBlank(name)) {
                conditions.add('Name LIKE \'%' + String.escapeSingleQuotes(name) + '%\'');
            }
            if (!String.isBlank(industry)) {
                conditions.add('Industry = \'' + String.escapeSingleQuotes(industry) + '\'');
            }
            if (!conditions.isEmpty()) {
                soql += ' WHERE ' + String.join(conditions, ' AND ');
            }
            
            List<Account> accounts = Database.query(soql);
            for (Account acc : accounts) {
                AccountSOAPResponse resp = new AccountSOAPResponse();
                resp.accountId = acc.Id;
                resp.message = 'Account found: ' + acc.Name + ', Industry: ' + acc.Industry;
                responses.add(resp);
            }
        } catch (Exception e) {
            AccountSOAPResponse errorResp = new AccountSOAPResponse();
            errorResp.message = 'Error searching accounts: ' + e.getMessage();
            responses.add(errorResp);
        }
        return responses;
    }
}