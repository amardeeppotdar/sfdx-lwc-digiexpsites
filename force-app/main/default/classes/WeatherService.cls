public with sharing class WeatherService {
    @AuraEnabled
    public static WeatherDTO getWeather(Decimal lat, Decimal longit) {
        // Callout to external weather API using lat and long
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint('https://api.open-meteo.com/v1/forecast?latitude=' + lat + '&longitude=' + longit + '&current=temperature_2m,wind_speed_10m&timezone=auto');
        request.setMethod('GET');
        HttpResponse response = http.send(request);
        
        WeatherDTO dto = new WeatherDTO();

        if (response.getStatusCode() == 200) {
            // Process the response and update records or perform necessary actions
            String responseBody = response.getBody();
            // Parse the response and extract weather data
            Map<String, Object> weatherData = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
            Map<String, Object> currentConditions = (Map<String, Object>) weatherData.get('current');
            dto.temperature = String.valueOf(currentConditions.get('temperature_2m'));
            dto.currentTime = String.valueOf(currentConditions.get('time'));
            dto.windSpeed = String.valueOf(currentConditions.get('wind_speed_10m'));
        } else {
            // Handle error response
            System.debug('Error calling weather API: ' + response.getStatusCode() + ' - ' + response.getBody());
        }
        return dto;
    }
}