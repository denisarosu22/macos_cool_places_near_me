# CoolPlacesNearMe -macOS Development homework

Rosu Denisa Florentina

## task
write a class `CoolPlacesNearMe` that gets a json with places, a reference point (Apriorit office, 48.471207, 35.038810) and a radius in km, and prints in console the places that are inside the radius with their distance in km.

## what i did
- made Decodable structs that match the json format (candidates -> geometry -> location -> lat/lng, name) so JSONDecoder parses it automaticaly
- Coordinate struct that checks if latitude and longitude are valid
- DistanceCalculator protocol + HaversineDistanceCalculator for the distance (haversine formula, earth radius 6371 km). i used the formula directly because CoreLocation is not available on the online compiler
- the class CoolPlacesNearMe decodes the json, calculates distance for every place, keeps only the ones in the radius and sorts them from nearest to farthest
- custom errors (CoolPlacesError) for invalid json, invalid coordinates and invalid radius, all caught in main

## how to run
i dont have a mac so i used the online compiler https://swiftfiddle.com  
the json is put directly in the code as a string because the online compiler doesnt support files as input.
just paste CoolPlacesNearMe.swift there and press Run

## output
radius = 2 km

```
Reference point: Apriorit office (48.471207, 35.03881)
Places within 2.00 km:
1. Have Coffee - 0.20 km
2. Coffee Life - 0.22 km
3. AROMA KAVA - 0.70 km
4. Mr. Coffee - 0.87 km
5. DoubleDecker - 1.13 km
```

screenshot:
![output](output.png)
