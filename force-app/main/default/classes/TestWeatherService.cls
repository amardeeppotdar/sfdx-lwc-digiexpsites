@isTest
global class TestWeatherService {
    
    global class TestWeatherServiceMock implements HttpCalloutMock{
        global HttpResponse respond(HttpRequest req){
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"current":{"time":"2026-02-17T23:15","interval":900,"temperature_2m":22.2,"wind_speed_10m":3.4}}');
            return res;
        }
    }
    
    global class TestWeatherServiceErrorMock implements HttpCalloutMock{
        global HttpResponse respond(HttpRequest req){
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody('{"Error":"Internal Server Error"}');
            return res;
        }
    }
    
    @isTest
    static void testGetWeather() {
        Test.setMock(HttpCalloutMock.class, new TestWeatherServiceMock());
        Test.startTest();
        WeatherDTO dto = WeatherService.getWeather(18.5196, 73.8554);
        Test.stopTest();

        System.assertNotEquals(null,dto, 'DTO should not be null');
        System.assertEquals('20.3',dto.temperature, 'Temp should match mock');
        System.assertEquals('2026-02-17T10:00:00Z',dto.currentTime, 'Time should match mock');
        System.assertEquals('10.6',dto.windSpeed, 'WInd speed should match mock');
    }
    
    @isTest
    static void testGetWeatherError() {
        Test.setMock(HttpCalloutMock.class, new TestWeatherServiceErrorMock());
        Test.startTest();
        WeatherDTO dto = WeatherService.getWeather(18.5196, 73.8554);
        Test.stopTest();

        System.assertNotEquals(null,dto, 'DTO returned null error');
        System.assertEquals(null,dto.temperature, 'Temp returned null error');
        System.assertEquals(null,dto.currentTime, 'Time returned null error');
        System.assertEquals(null,dto.windSpeed, 'WInd speed returned null error');
    }
}