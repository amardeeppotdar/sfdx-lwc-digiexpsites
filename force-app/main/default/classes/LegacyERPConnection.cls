global class LegacyERPConnection extends DataSource.Connection {
    private DataSource.ConnectionParams params;
    global LegacyERPConnection(DataSource.ConnectionParams params){
        this.params = params;
    }
    global LegacyERPConnection(){}
    
    override global List<DataSource.Table> sync(){
        List<DataSource.Table> tables = new List<DataSource.Table>();
        List<DataSource.Column> colums = new List<DataSource.Column> {
            DataSource.Column.text('Name', 255),
                DataSource.Column.text('Email', 255),
                DataSource.Column.url('DisplayUrl'),
                DataSource.Column.text('Status', 100),
                DataSource.Column.number('Balance', 18, 2),
                DataSource.Column.text('ExternalId', 255)
                };
                    tables.add(DataSource.Table.get('Customer', 'Name', colums));
        return tables;
    }
    
    global override DataSource.TableResult query(DataSource.QueryContext context){
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:Legacy_ERP_API/amardeeppotdar/legacyerp/customers');
        req.setMethod('GET');
        req.setHeader('Content-Type','application/json');
        Http http = new Http();
        HttpResponse res = http.send(req);
        
        if(res.getStatusCode() != 200){
            return DataSource.TableResult.error('API Error : '+res.getStatusCode());
        }
        List<Object> customersData = (List<Object>) JSON.deserializeUntyped(res.getBody());
        List<Map<String,Object>> rows = new List<Map<String,Object>>{};
            
            for(Object customerObj : customersData){
                Map<String,Object> customer = (Map<String,Object>) customerObj;
                Map<String,Object> row = new Map<String,Object>{};
                    Boolean passFilter = isItPass(customer, context.tableSelection.filter);
                if(passFilter) {
                    String recId = String.valueOf(customer.get('id'));
                    row.put('ExternalId',recId);
                    row.put('Name', customer.get('name'));
                    row.put('Email', customer.get('email'));
                    row.put('Balance', customer.get('balance'));
                    row.put('Status', customer.get('status'));
                    row.put('City', customer.get('city'));
                    row.put('DisplayUrl', 'https://my-json-server.typicode.com/amardeeppotdar/legacyerp/customers/' +recId);
                    rows.add(row);
                }
            }
        return DataSource.TableResult.get(context, rows);
    }
    
    private Boolean isItPass(Map<String,Object> customer, DataSource.Filter filter){
        if(filter == null) return true;
        String fieldName = filter.columnName;
        Object searchValue = filter.columnValue;
        DataSource.FilterType filterType = filter.type;
        List<DataSource.Filter> subfilters = filter.subfilters;
        
        if(fieldName != null && filterType == DataSource.FilterType.EQUALS){
            String searchId = String.valueOf(searchValue);
            String fieldApiName = (fieldName == 'ExternalId') ? 'id' : fieldName.toLowerCase(); 
            String custId = String.valueOf(customer.get(fieldApiName));
            return custId.equalsIgnoreCase(searchId);
        }
        if(subfilters != null) {
            for(DataSource.Filter subfilter : subfilters){
                if(!isItPass(customer, subfilter)){
                    return false;
                }
            }
            return true;
        }
        return true;
    }
}