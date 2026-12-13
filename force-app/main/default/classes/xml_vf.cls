public class xml_vf {
    public String xmlString {set; get;}
    public xml_vf(){
        string prefix = 'apex';
        string nameSpace = 'https://www.potdarfamily.com';
        
        List<String> techList = new List<String> {
            'Salesforce Development',
            'Salesforce Integration',
            'Salesforce Lightning Aura',
            'Salesforce Lightning Web Component'
                };
        
        Dom.Document doc = new Dom.Document();
        Dom.XmlNode root = doc.createRootElement('page', nameSpace, prefix);
        Dom.XmlNode main = root.addChildElement('pageBlock', nameSpace, prefix);
        
        for(String tech : techList){
            Dom.XmlNode techNode = main.addChildElement('pageBlockSection', nameSpace, prefix);
            techNode.addTextNode(tech);
        }
        xmlString = doc.toXmlString();
    }
}