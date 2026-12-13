/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : IntegrationService
 * Author          : Aarav Mehta
 * Created Date    : Feb 21, 2026
 * Last Modified By: Aarav Mehta
 * Last Modified On: Feb 25, 2026
 * Description     : Service class to enqueue integration jobs.
 * Purpose 		   : Provides a simple entry point for controllers, triggers, or other
 * 					 classes to schedule asynchronous integration work via IntegrationQueue.
 * Change History  :
 *  Date          │     Author      │   Change
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 *  Feb 21, 2026  │ Aarav Mehta │ Initial version
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */
public class IntegrationService {
    /**
     * Enqueues an IntegrationQueue job with the given parameters.
     * @param configName      DeveloperName of Integration_Config__mdt
     * @param body            Optional request body
     * @param records         Optional list of SObjects for payload
     * @param runtimeEndpoint Optional map for dynamic endpoint placeholders
     */
    public static void enqueueIntegrationJob(
        String configName,
        String body,
        List<SObject> records,
        Map<String,Object> runtimeEndpoint
    ) {
        // Create queue job
        IntegrationQueue queue = new IntegrationQueue(configName, body, records, runtimeEndpoint);
        
        // Enqueue for async execution
        System.enqueueJob(queue);
    }
}