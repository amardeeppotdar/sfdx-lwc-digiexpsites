/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : RestLead
 * Author          : Aarav Mehta
 * Created Date    : May 14, 2026
 * Last Modified By: Aarav Mehta
 * Last Modified On: May 14, 2026
 * Description     : Dynamic REST API to fetch and filter Lead records.
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */
@RestResource(urlMapping='/restdoc/*')
global class RestDoc {
    @HttpPost
    global static String createDoc(String docStr) {
        try {
			Map<String,Object> data = (Map<String,Object>) JSON.deserializeUntyped(docStr);
            Document newDoc = new Document();
            newDoc.Name = (String) data.get('Name');
            newDoc.ContentType = (String) data.get('ContentType');
            newDoc.Type = (String) data.get('Type');
            newDoc.FolderId = '00lgK000008s6obQAA';
            newDoc.Body = EncodingUtil.base64Decode((String) data.get('Body'));
            newDoc.IsPublic = true;
            insert newDoc;
            return 'Doc created with ID: ' + newDoc.Id;
        } catch (Exception e) {
            return 'Error creating Doc: ' + e.getMessage();
        }
    }
}