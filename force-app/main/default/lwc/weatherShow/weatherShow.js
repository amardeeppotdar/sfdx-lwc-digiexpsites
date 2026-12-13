import { LightningElement } from 'lwc';
import getWeather from '@salesforce/apex/WeatherService.getWeather';

export default class WeatherShow extends LightningElement {
    latitude = 19.0760; // Default to Mumbai's latitude
    longitude = 72.8777; // Default to Mumbai's longitude
    temperature;
    currentTime;
    windSpeed;

    get mapCenter() { 
        return { location: 
            { 
                Latitude: this.latitude || 20.5937, 
                Longitude: this.longitude || 78.9629 
            } }; 
        } 
    get mapMarkers() { 
        return this.latitude && this.longitude ? 
        [ { location: 
            { 
                Latitude: this.latitude, 
                Longitude: this.longitude 
            }, 
            title: 'Selected Location' 
        } ] : 
        []; 
    }
    /* 
    //Fetching weather data directly from the API in the client-side
    //It is not recommended due to CORS issues and security concerns. Instead, 
    // it's better to fetch the data from the server-side (Apex) and then pass it to the client-side. 
    // However, if you want to see how it can be done using JavaScript, here's an example of how you might implement it:
    getFetchWeather(){
            fetch('https://api.open-meteo.com/v1/forecast?latitude=19.0760&longitude=72.8777&current_weather=true')
            .then(response => response.json())
            .then(data => {
                console.log('Weather data:', data);
            })
            .catch(error => {
                console.error('Error fetching weather data:', error);
            });    
    }
    */

    handleLonChange(event) {
        this.longitude = parseFloat(event.target.value);
    }

    fetchWeather() {
        getWeather({ lat: this.latitude, longit: this.longitude })
            .then(result => {
                this.temperature = result.temperature;
                this.currentTime = result.currentTime;
                this.windSpeed = result.windSpeed;
            })
            .catch(error => {
                console.error('Error fetching weather data:', error);
            });
    }
}