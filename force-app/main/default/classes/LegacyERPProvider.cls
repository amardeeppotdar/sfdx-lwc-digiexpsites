global class LegacyERPProvider extends DataSource.Provider {
    global override List<DataSource.AuthenticationCapability>
        getAuthenticationCapabilities() {
            return new List<DataSource.AuthenticationCapability>();
        }
    
    global override List<DataSource.Capability>
        getCapabilities() {
            List<DataSource.Capability> capabilities = new List<DataSource.Capability>();
            capabilities.add(DataSource.Capability.ROW_QUERY);
            return capabilities;
        }
    
    global override DataSource.Connection getConnection(
        DataSource.ConnectionParams params
    ) {
        return new LegacyERPConnection(params);
    }
}