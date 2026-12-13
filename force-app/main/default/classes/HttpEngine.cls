/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : HttpEngine
 * Author          : Aarav Mehta
 * Created Date    : Feb 19, 2026
 * Last Modified By: Aarav Mehta
 * Last Modified On: Feb 25, 2026
 * Description     : This class implements to call Http URL. It has DYNAMIC HEADER 
 * 					 JSON PARSING. It also has dynamic endpoint building using template
 *                   and runtime variables. It supports both single record and bulk 
 *                   operations by accepting List<SObject> and auto-serializing it into 
 *                   a "records" JSON payload for the Composite SObject API.
 * ──────────────────────────────────────────────────────────────────────────────
 * Usage Guidelines:
 * 
 * 1. Supported Methods:
 *    - Compatible with GET, POST, PATCH, PUT, and DELETE.
 *    - Note: Salesforce SObject API prefers PATCH for updates; PUT is rarely used.
 *
 * 2. Body Handling:
 *    - POST / PATCH / PUT → Requires a body. If no body string is passed, the 
 *      class auto‑serializes List<SObject> into a JSON "records" payload.
 *    - GET / DELETE → No body is sent. 
 *    - GET / DELETE → Pass records having Ids for dynamic endpoint construction.
 *    - For GET, fields must be specified in config for dynamic endpoint construction.
 * 3. Endpoint Rules:
 *    - Endpoint URL should be the base domain (e.g., https://myorg.my.salesforce.com).
 *    - Endpoint Path must start with /services/data/vXX.X/composite/sobjects (avoid duplication).
 *    - Final endpoint = Endpoint URL + Endpoint Path.
 *    - If using Named Credential, Endpoint URL is ignored and final endpoint starts
 *      with callout:Named_Credential_Name.
 *    - If using inputEndpoint map, placeholders in Endpoint Path (e.g., {recordId})
 *      are replaced with URL‑encoded values at runtime. And no need to pass record 
 *      Ids in inputEndpoint map for GET/DELETE as they are extracted from records and 
 *      appended as query params.
 *    - If you only Ids and dont have records, then add in inputEndpoint map as 
 *      {recordId} and it will be replaced in endpoint path.
 *    - Add placeholders if you dont have records to pass but want to build dynamic endpoint with Ids. 
 *    - For example, if you want to pass only record Ids for GET/DELETE, then add {recordId} 
 *      placeholder in endpoint path and pass record Ids in inputEndpoint map as key value pair. 
 *      The class will replace the placeholder with the Ids and build the final endpoint.
 *
 * 4. Headers:
 *    - Content-Type and Accept are set from Integration Config.
 *    - Authorization is set from Access Token or Named Credential.
 *    - Additional headers can be passed via Header_JSON__c (JSON format).
 *
 * 5. Records:
 *    - For bulk inserts/updates, pass a List<SObject>; the class wraps them into 
 *      a "records" JSON payload for the Composite SObject API.
 *    - For single record operations, pass either a body string or a list with one record.
 *    - Http engine supports both single‑record DELETE (endpoint only) 
 *    - and bulk DELETE (composite payload).
 *
 * 6. Logging:
 *    - Every callout is logged in Integration_Log__c with request, response, 
 *      status, and error message.
 *
 * 7. Best Practices:
 *    - Use Named Credentials for authentication instead of hardcoded tokens.
 *    - Always verify Endpoint URL + Path concatenation in debug logs.
 *    - For DELETE, ensure only the record Id is in the endpoint; no body required.
 *    - (Recommended)
 *    - Keep Endpoint URL as:
*       https://myOrg.com
*     - Set Endpoint Path as:
*       /services/data/vXX.X/composite/sobjects
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Change History  :
 *  Date          │   Author      	  │   Change
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 *  Feb 19, 2026  │ Aarav Mehta   │ Initial version
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */

public with sharing class HttpEngine {

    /**
     * Main entry point for sending HTTP requests
     */
    public static HttpResponse sendRequest(
        Integration_Config__mdt config,
        String body,
        List<SObject> inputRecords,
        Map<String,Object> inputEndpoint
    ){
        if(config == null){
            throw new CalloutException('Integration config not found');
        }

        // Clone inputs safely
        List<SObject> records = (inputRecords != null) ? new List<SObject>(inputRecords) : new List<SObject>();
        Map<String,Object> runtimeEndpoint = (inputEndpoint != null) ? new Map<String,Object>(inputEndpoint) : new Map<String,Object>();

        HttpRequest req = new HttpRequest();
        Http http = new Http();

        // Apply headers
        setHeaders(req, config);

        // Build endpoint
        String finalEndpoint = buildDynamicEndpoint(config, runtimeEndpoint, extractIds(records), getRecordType(records));
        req.setEndpoint(finalEndpoint);
        req.setMethod(config.HTTP_Method__c);

        // Handle body for POST/PATCH
        if(needsBody(config.HTTP_Method__c, body, records)){
            req.setBody(buildStructuredPayload(records, config.HTTP_Method__c));
        } else if(!String.isBlank(body)){
            req.setBody(body);
        }

        HttpResponse res = http.send(req);
        logCallout(config, res, req, getRecordType(records));
        return res;
    }

    /**
     * Apply headers from config
     */
    private static void setHeaders(HttpRequest req, Integration_Config__mdt config){
        if(!String.isEmpty(config.Content_Type__c)){
            req.setHeader('Content-Type', config.Content_Type__c);
            req.setHeader('Accept', config.Content_Type__c);
        }
        if(!String.isEmpty(config.Access_Token__c) && String.isEmpty(config.Named_Credential__c)){
            req.setHeader('Authorization','Bearer ' + config.Access_Token__c);
        }
        if(!String.isBlank(config.Header_JSON__c)){
            Map<String,Object> headers = (Map<String,Object>) JSON.deserializeUntyped(config.Header_JSON__c);
            for(String key : headers.keySet()){
                req.setHeader(key, String.valueOf(headers.get(key)));
            }
        }
    }

    /**
     * Build endpoint dynamically
     */
    public static String buildDynamicEndpoint(
        Integration_Config__mdt config,
        Map<String,Object> runtimeEndpoint,
        List<String> recordIds,
        String recordTypeName
    ){
        String template = config.Endpoint_Path__c;
        if(String.isBlank(template)){
            throw new CalloutException('Endpoint template missing');
        }

        // Replace placeholders
        if(runtimeEndpoint != null && !runtimeEndpoint.isEmpty()){
            for(String key : runtimeEndpoint.keySet()){
                template = template.replace(
                    '{' + key + '}',
                    EncodingUtil.urlEncode(String.valueOf(runtimeEndpoint.get(key)), 'UTF-8')
                );
            }
        }

        String base = (!String.isBlank(config.Named_Credential__c)) ? 'callout:' + config.Named_Credential__c : config.Endpoint_url__c;
        String endpoint = base + template;

        // Special handling for GET/DELETE
        if(config.HTTP_Method__c == 'GET' && recordIds != null && !recordIds.isEmpty()){
            endpoint += '/' + recordTypeName + '?ids=' + String.join(recordIds, ',') + '&fields=' + config.Get_Fields__c;
        }
        if(config.HTTP_Method__c == 'DELETE' && recordIds != null && !recordIds.isEmpty()){
            endpoint += '?ids=' + String.join(recordIds, ',');
        }

        return endpoint;
    }

    /**
     * Build JSON payload for POST/PATCH/DELETE/GET
     */
    private static String buildStructuredPayload(List<SObject> records, String method){
        if(records == null || records.isEmpty()) return null;

        Map<String,Object> wrapper = new Map<String,Object>();
        wrapper.put('allOrNone', true);

        if(method == 'POST' || method == 'PATCH'){
            wrapper.put('records', records);
        } else {
            wrapper.put('compositeRequest', records);
        }

        return JSON.serialize(wrapper);
    }

    /**
     * Utility: Extract Ids from records
     */
    private static List<String> extractIds(List<SObject> records){
        List<String> ids = new List<String>();
        for(SObject sobj : records){
            if(sobj.Id != null) ids.add(String.valueOf(sobj.Id));
        }
        return ids;
    }

    /**
     * Utility: Get record type name
     */
    private static String getRecordType(List<SObject> records){
        return (!records.isEmpty()) ? String.valueOf(records[0].getSObjectType()) : 'N/A';
    }

    /**
     * Utility: Check if body is required
     */
    private static Boolean needsBody(String method, String body, List<SObject> records){
        return (method == 'POST' || method == 'PATCH' || method == 'PUT') && (String.isBlank(body) && !records.isEmpty());
    }

    /**
     * Log callout results
     */
    public static void logCallout(
        Integration_Config__mdt config,
        HttpResponse response,
        HttpRequest request,
        String recordType
    ){
        Integration_Log__c log = new Integration_Log__c();
        log.Integration_Name__c = config.DeveloperName;
        log.Request_Body__c = request.getBody();
        log.HTTP_Method__c = config.HTTP_Method__c;
        log.Endpoint__c = request.getEndpoint();
        log.SObject_Name__c = recordType;
        if(response != null){
            log.Response__c = response.getBody();
            log.HTTP_Status_Code__c = response.getStatusCode();
            log.Status__c = (response.getStatusCode() >= 200 && response.getStatusCode() < 300) ? 'Success' : 'Failed';
            log.Error_Message__c = response.getStatus() + ' ' + response.getStatusCode();
        } else {
            log.Status__c = 'Failed';
        }

        SObjectAccessDecision decision = Security.stripInaccessible(AccessType.CREATABLE, new List<SObject>{log});
        insert decision.getRecords();
    }

}