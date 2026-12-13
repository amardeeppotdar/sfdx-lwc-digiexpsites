/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : IntegrationService
 * Author          : Aarav Mehta
 * Created Date    : Feb 21, 2026
 * Last Modified By: Aarav Mehta
 * Last Modified On: Feb 25, 2026
 * Description     : Queueable class to run HttpEngine asynchronously. 
 * Purpose         : Simply enqueue integration requests and let HttpEngine handle
 *                   all endpoint building, payload construction, and logging.
 * Change History  :
 *  Date          │     Author      │   Change
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 *  Feb 21, 2026  │ Aarav Mehta │ Initial version
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */
public class IntegrationQueue implements Queueable, Database.AllowsCallouts {
    public String configName;
    public String body;
    public List<SObject> records;
    public Map<String,Object> runtimeEndpoint;
    
    /**
     * Constructor to initialize queue parameters
     */
    public IntegrationQueue(
        String configName,
        String body,
        List<SObject> records,
        Map<String,Object> runtimeEndpoint
    ){
        this.configName = configName;
        this.records = records;
        this.body = body;
        this.runtimeEndpoint = runtimeEndpoint;
    }
    
    /**
     * Loads integration config and delegates execution to HttpEngine.
     */
    public void execute(QueueableContext context) {
        Integration_Config__mdt config = Integration_Config__mdt.getInstance(configName);
        if(config == null || !config.Active__c){
            // Config missing or inactive → skip execution
            return;
        }
        
        // Delegate everything to HttpEngine
        HttpResponse res = HttpEngine.sendRequest(config, body, records, runtimeEndpoint);
        
        // HttpEngine already handles logging internally
    }
}