import { LightningElement } from 'lwc';

export default class Xml2json extends LightningElement {
    xmlInput = '';
    jsonOutput = '';

    handleInputChange(event) {
        this.xmlInput = event.target.value;
    }

    // Performance optimization: avoid string concatenation and parse the XML structure more efficiently
    convertXmlToJson() {
        this.jsonOutput = ''; // Clear previous output
        // Step 1: Create DOM Parser space
        const parser = new DOMParser();

        // Load XML String into Document
        const doc = parser.parseFromString(this.xmlInput, "application/xml");

        // Step 2: Get Root Element
        const root = doc.documentElement;
        let parseData = '{ \n \"' + root.nodeName + '\": { ' + '\n'; // Apex: root.getName()

        // Get Child Elements (filtering out whitespace/text nodes)
        const childList = Array.from(root.children);

        // Loop through each child node
        childList.forEach(child => {
            // Apex: parsedata = parsedata + '\n' + child.getName();
            parseData += '\n' + '\"' + child.nodeName + '\"';
            if (child.children.length > 0) {
                parseData += ': {';
                const grandChildList = Array.from(child.children);
                grandChildList.forEach(grandChild => {
                    if (grandChild.children.length > 0) {
                        parseData += '\n' + '\"' + grandChild.nodeName + '\"' + ': {';
                        const greatGrandChildList = Array.from(grandChild.children);
                        greatGrandChildList.forEach(greatGrandChild => {
                            parseData += '\n' + '\"' + greatGrandChild.nodeName + '\"' + ': ' + '\"' + greatGrandChild.textContent + '\"';
                            if (greatGrandChild !== greatGrandChildList[greatGrandChildList.length - 1]) {
                                parseData += ',';
                            }
                        });
                        parseData += '\n' + '       }';
                    } else {
                        parseData += '\n"' + grandChild.nodeName + '": "' + grandChild.textContent + '"';
                    }
                    if (grandChild !== grandChildList[grandChildList.length - 1]) {
                        parseData += ',';
                    }
                });
                parseData += '\n' + '       }';
            } else {
                // Apex: parsedata = parsedata + ':' + child.getText();
                parseData += ': ' + '\"' + child.textContent + '\"';
            }
            if (child !== childList[childList.length - 1]) {
                parseData += ',';
            }
        });
        parseData += '\n' + '       }' + '\n' + '}';
        this.jsonOutput = parseData;
    }

    convertXml2Json() {
        this.jsonOutput = ''; // Clear previous output
        const parser = new DOMParser();
        const doc = parser.parseFromString(this.xmlInput, "application/xml");
        const root = doc.documentElement;

        const jsonObj = {};
        const childObj = {};

        Array.from(root.children).forEach(child => {
            childObj[child.nodeName] = child.textContent;
        });

        jsonObj[root.nodeName] = childObj;

        // JSON.stringify with `null, 2` formats it cleanly with 2-space indentation
        this.jsonOutput = JSON.stringify(jsonObj, null, 2);
    }
}