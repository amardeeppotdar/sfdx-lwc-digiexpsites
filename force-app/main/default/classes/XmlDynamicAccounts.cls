public class XmlDynamicAccounts{
    public string xmlString {get; set;}
    public void displayXML() {
        // 1. Fetch Accounts with child Contacts
        List<Account> accList = [
            SELECT Name, Phone, Industry, 
            (SELECT LastName, FirstName, Email 
             FROM Contacts 
             WHERE Email != null AND FirstName != null) 
            FROM Account 
            WHERE Phone != null
        ];
        
        // 2. Initialize XML Document and Root Element
        Dom.Document doc = new Dom.Document();
        Dom.XmlNode root = doc.createRootElement('Accounts', null, null);
        
        // 3. Loop through Accounts
        for (Account acc : accList) {
            Dom.XmlNode branch = root.addChildElement('Account', null, null);
            
            // Set Account Attributes (handling potential nulls safely)
            if (acc.Name != null) branch.setAttribute('Name', acc.Name);
            if (acc.Phone != null) branch.setAttribute('Mobile', acc.Phone);
            if (acc.Industry != null) branch.setAttribute('Business', acc.Industry);
            
            // 4. Check and Loop through Child Contacts
            if (acc.Contacts != null && !acc.Contacts.isEmpty()) {
                Dom.XmlNode branch2 = branch.addChildElement('Contacts', null, null);
                
                for (Contact con : acc.Contacts) {
                    Dom.XmlNode b2c = branch2.addChildElement('Contact', null, null);
                    
                    if (con.FirstName != null) b2c.setAttribute('FirstName', con.FirstName);
                    if (con.LastName != null) b2c.setAttribute('LastName', con.LastName);
                    if (con.Email != null) b2c.setAttribute('Email', con.Email);
                }
            }
        }
        
        // Print XML string to Debug Log
        xmlString = doc.toXmlString();
        system.debug(xmlString);
    }
}