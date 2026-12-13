/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : accounts
 * Author          : Aarav Mehta
 * Created Date    : Mar 6, 2026
 * Last Modified By: Aarav Mehta
 * Last Modified On: Mar 6, 2026
 * Description     : This class implements for......
 *  
 * Change History  :
 *  Date         │     Author      │   Change
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 *  Mar 6, 2026  │ Aarav Mehta │ Initial version
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――― ――――――――――― ――――― ――
 */

@RestResource(urlMapping='/myservice/*')
global with sharing class accounts {

	@HttpGet
	global static void doGet() {
		RestRequest req = RestContext.request;
		RestResponse res = RestContext.response;
	}

	@HttpPost
	global static void doPost() {
		RestRequest req = RestContext.request;
		RestResponse res = RestContext.response;
	}

	@HttpDelete
	global static void doDelete() {
		RestRequest req = RestContext.request;
		RestResponse res = RestContext.response;
	}

}