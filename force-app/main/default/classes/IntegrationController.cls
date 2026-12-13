public with sharing class IntegrationController {
        
        @AuraEnabled(cacheable=false)
        public static String callIntegration(String configName, String body, List<SObject> inputRecords, Map<String, Object> inputEndpoint) {
            Integration_Config__mdt config = Integration_Config__mdt.getInstance(configName);
            if(config == null || !config.Active__c){
                // Config missing or inactive → skip execution
                return null;
            }
            Map<String,Object> runtimeEndpoint = (inputEndpoint != null) ? new Map<String,Object>(inputEndpoint) : new Map<String,Object>();
            HttpRequest req = new HttpRequest();
            Http http = new Http();
            String template = config.Endpoint_Path__c;
            if(String.isBlank(template)){
                throw new CalloutException('Endpoint template missing');
            }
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
        // Apply headers
        setHeaders(req, config);
        req.setEndpoint(endpoint);
        req.setMethod(
            String.isBlank(config.HTTP_Method__c)
            ? 'POST'
            : config.HTTP_Method__c
            );
        if(!String.isBlank(body) &&
        config.HTTP_Method__c != 'GET'){
            req.setBody(body);
        }
        try{
            HttpResponse res = http.send(req);
            if(res.getStatusCode() >= 300){
                HttpEngine.logCallout(config, res, req, 'Geeta');
            }
            return res.getBody();
        }
        catch(Exception e){
            System.debug('Error : ' + e.getMessage());
            throw e;
        }
    }
    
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
}