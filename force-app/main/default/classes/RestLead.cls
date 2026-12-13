/**
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
* Class Name      : RestLead
* Author          : Aarav Mehta
* Created Date    : May 14, 2026
* Last Modified By: Aarav Mehta
* Last Modified On: May 14, 2026
* Description     : Dynamic REST API to fetch, create, and filter Lead records.
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
*/
@RestResource(urlMapping='/leadrest/*')
global class RestLead {
    
    private static final String SHARED_SECRET = '98A893BA9EA9937F3AE17717186DFC63CBFF84E94E6672534C9DD063EC1A97EE';

    @HttpGet
    global static List<LeadWrapper> getLeads() {
        List<FieldDefinition> fieldList = [
            SELECT QualifiedApiName 
            FROM FieldDefinition 
            WHERE EntityDefinition.QualifiedApiName = 'Lead'
        ];
        
        // Map lower-case param names to exact Salesforce API Names
        Map<String, String> fieldMap = new Map<String, String>();
        for (FieldDefinition fld : fieldList) {
            fieldMap.put(fld.QualifiedApiName.toLowerCase(), fld.QualifiedApiName);
        }
        
        Map<String, String> paramsMap = RestContext.request.params;
        String soql = 'SELECT Id, Name, Industry, Status, Rating FROM Lead';
        List<String> conditions = new List<String>();
        
        for (String key : paramsMap.keySet()) {
            String lowerKey = key.toLowerCase();
            
            if (!fieldMap.isEmpty() && fieldMap.containsKey(lowerKey)) {
                String exactApiName = fieldMap.get(lowerKey);
                String val = paramsMap.get(key);
                
                if (String.isNotBlank(val)) {
                    if (val.equalsIgnoreCase('notnull')) {
                        conditions.add(exactApiName + ' != null');
                    } else {
                        conditions.add(exactApiName + ' = \'' + String.escapeSingleQuotes(val) + '\'');
                    }
                }
            }
        }
        
        if (!conditions.isEmpty()) {
            soql += ' WHERE ' + String.join(conditions, ' AND ');
        }
        
        List<Lead> ldList = Database.query(soql);
        List<LeadWrapper> ldWrapList = new List<LeadWrapper>();
        
        for (Lead ld : ldList) {
            LeadWrapper ldWrap = new LeadWrapper();
            ldWrap.ldRecord = ld;
            ldWrapList.add(ldWrap);
        }
        
        return ldWrapList;
    }
    
    @HttpPost
    global static String createLead(Lead newLead) {
        if (RestContext.response == null) {
            RestContext.response = new RestResponse();
        }

        // 1. Extract custom JWT header
        String token = RestContext.request.headers.get('X-Custom-JWT');
        
        if (String.isBlank(token)) {
            RestContext.response.statusCode = 401;
            return 'Error: Missing X-Custom-JWT header.';
        }
        
        // 2. Validate token signature and expiration
        if (!validateHS256Token(token, SHARED_SECRET)) {
            RestContext.response.statusCode = 403;
            return 'Error: Invalid or expired JWT signature.';
        }

        try {
            insert newLead;
            RestContext.response.statusCode = 201;
            return 'Lead created with ID: ' + newLead.Id;
        } catch (Exception e) {
            RestContext.response.statusCode = 400;
            return 'Error creating Lead: ' + e.getMessage();
        }
    }
    
    @HttpDelete
    global static String deleteLead() {
        String leadId = RestContext.request.params.get('id');
        try {
            Lead ld = [SELECT Id FROM Lead WHERE Id = :leadId LIMIT 1];
            delete ld;
            return 'Lead deleted with ID: ' + leadId;
        } catch (Exception e) {
            return e.getMessage();
        }
    }

    global class LeadWrapper {
        global Lead ldRecord { get; set; }
    }
    
    /**
     * Validates HS256 JWT signature and expiration timestamp
     */
    private static Boolean validateHS256Token(String token, String secretKey) {
        try {
            List<String> parts = token.split('\\.');
            if (parts.size() != 3) {
                return false; 
            }
            
            String unsignedToken = parts[0] + '.' + parts[1];
            String providedSignature = parts[2];
            
            // Re-calculate the expected HMAC-SHA256 signature
            Blob expectedBlob = Crypto.generateMac(
                'HmacSHA256', 
                Blob.valueOf(unsignedToken), 
                Blob.valueOf(secretKey)
            );
            
            String expectedSignature = base64UrlEncode(expectedBlob);
            
            // 1. Signature Check
            if (providedSignature != expectedSignature) {
                return false; 
            }
            
            // 2. Expiration Check (Safe Base64URL parsing)
            String standardBase64Payload = padBase64(parts[1]);
            String payloadJson = EncodingUtil.base64Decode(standardBase64Payload).toString();
            Map<String, Object> payload = (Map<String, Object>) JSON.deserializeUntyped(payloadJson);
            
            Object expObj = payload.get('exp');
            if (expObj == null) {
                return false;
            }

            Long exp = Long.valueOf(String.valueOf(expObj));
            Long now = System.currentTimeMillis() / 1000;
            
            return exp > now;
        } catch (Exception ex) {
            // Catches any malformed token inputs cleanly
            return false;
        }
    }
    
    private static String base64UrlEncode(Blob input) {
        return EncodingUtil.base64Encode(input)
            .replace('+', '-')
            .replace('/', '_')
            .replace('=', '');
    }
    
    private static String padBase64(String base64Url) {
        String base64 = base64Url.replace('-', '+').replace('_', '/');
        while (Math.mod(base64.length(), 4) != 0) {
            base64 += '=';
        }
        return base64;
    }
}