//CoolPlacesNearMe - macOS Development homework
//Rosu Denisa Florentina
import Foundation

// MARK: - JSON Models

struct Location: Decodable {
    let lat: Double
    let lng: Double
}

struct Geometry: Decodable {
    let location: Location
}

struct Candidate: Decodable {
    let name: String
    let geometry: Geometry
}

struct PlacesResponse: Decodable {
    let candidates: [Candidate]
}

// MARK: - Errors

enum CoolPlacesError: Error, CustomStringConvertible {
    case invalidLatitude(Double)
    case invalidLongitude(Double)
    case invalidRadius(Double)
    case invalidJSON(String)

    var description: String {
        switch self {
        case .invalidLatitude(let value):
            return "Invalid latitude: \(value). Must be between -90 and 90."
        case .invalidLongitude(let value):
            return "Invalid longitude: \(value). Must be between -180 and 180."
        case .invalidRadius(let value):
            return "Invalid radius: \(value) km. Must be greater than 0."
        case .invalidJSON(let details):
            return "Invalid JSON: \(details)"
        }
    }
}

// MARK: - Coordinate
struct Coordinate {
    let latitude: Double
    let longitude: Double

    init(latitude: Double, longitude: Double) throws {
        guard (-90.0...90.0).contains(latitude) else {
            throw CoolPlacesError.invalidLatitude(latitude)
        }
        guard (-180.0...180.0).contains(longitude) else {
            throw CoolPlacesError.invalidLongitude(longitude)
        }
        self.latitude=latitude
        self.longitude=longitude
    }
}

// MARK: - Distance Calculation

protocol DistanceCalculator {
    func distanceInKilometers(from start: Coordinate, to end: Coordinate) -> Double
}

struct HaversineDistanceCalculator: DistanceCalculator {
    private let earthRadiusKm = 6371.0

    func distanceInKilometers(from start: Coordinate, to end: Coordinate) -> Double {
        let lat1 = start.latitude * .pi / 180
        let lat2 = end.latitude * .pi / 180
        let deltaLat = (end.latitude - start.latitude) * .pi / 180
        let deltaLon = (end.longitude - start.longitude) * .pi / 180

        let a = sin(deltaLat / 2) * sin(deltaLat / 2) +
            cos(lat1) * cos(lat2) * sin(deltaLon / 2) * sin(deltaLon / 2)
        let c = 2 * atan2(sqrt(a), sqrt(1 - a))

        return earthRadiusKm * c
    }
}

// MARK: - Result
struct PlaceDistance {
    let name: String
    let distanceKm: Double
}

// MARK: - CoolPlacesNearMe
final class CoolPlacesNearMe {
    private let referencePoint: Coordinate
    private let radiusKm: Double
    private let calculator: DistanceCalculator

    init(referencePoint: Coordinate,
         radiusKm: Double,
         calculator: DistanceCalculator = HaversineDistanceCalculator()) throws {
        guard radiusKm.isFinite, radiusKm > 0 else {
            throw CoolPlacesError.invalidRadius(radiusKm)
        }
        self.referencePoint = referencePoint
        self.radiusKm = radiusKm
        self.calculator = calculator
    }

    func findPlaces(in jsonData: Data) throws -> [PlaceDistance] {
        let response: PlacesResponse
        do {
            response = try JSONDecoder().decode(PlacesResponse.self, from: jsonData)
        } catch {
            throw CoolPlacesError.invalidJSON(String(describing: error))
        }

        let places = try response.candidates.map { candidate -> PlaceDistance in
            let location = candidate.geometry.location
            let coordinate = try Coordinate(latitude: location.lat, longitude: location.lng)
            let distance = calculator.distanceInKilometers(from: referencePoint, to: coordinate)
            return PlaceDistance(name: candidate.name, distanceKm: distance)
        }

        return places
            .filter { $0.distanceKm <= radiusKm }
            .sorted { $0.distanceKm < $1.distanceKm }
    }

    func printPlaces(in jsonData: Data) throws {
        let places=try findPlaces(in: jsonData)

        print("Places within \(String(format: "%.2f", radiusKm)) km:")
        if places.isEmpty {
            print("No places found!")
            return
        }
        for (index, place) in places.enumerated() {
            print("\(index + 1). \(place.name) - \(String(format: "%.2f", place.distanceKm)) km")
        }
    }
}

// MARK: - Main
let placesJSON = """
{
  "candidates": [
    { "geometry": { "location": { "lat": 48.470247, "lng": 35.036206 } }, "name": "Coffee Life" },
    { "geometry": { "location": { "lat": 48.469434, "lng": 35.038985 } }, "name": "Have Coffee" },
    { "geometry": { "location": { "lat": 48.466561, "lng": 35.045186 } }, "name": "AROMA KAVA" },
    { "geometry": { "location": { "lat": 48.463783, "lng": 35.042595 } }, "name": "Mr. Coffee" },
    { "geometry": { "location": { "lat": 48.463516, "lng": 35.048889 } }, "name": "DoubleDecker" },
    { "geometry": { "location": { "lat": 48.425694, "lng": 35.025487 } }, "name": "Mocco bar" },
    { "geometry": { "location": { "lat": 48.451214, "lng": 35.057789 } }, "name": "Confetti" },
    { "geometry": { "location": { "lat": 48.460239, "lng": 35.069301 } }, "name": "One dollar bar" },
    { "geometry": { "location": { "lat": 48.459414, "lng": 35.064731 } }, "name": "Heisenberg Coffee Lab" },
    { "geometry": { "location": { "lat": 48.423311, "lng": 35.058121 } }, "name": "Sopranos" }
  ]
}
"""

let officeLatitude=48.471207
let officeLongitude=35.038810
let searchRadiusKm=2.0

do{
    let office=try Coordinate(latitude: officeLatitude, longitude: officeLongitude)
    print("Reference point: Apriorit office (\(officeLatitude), \(officeLongitude))")

    let finder=try CoolPlacesNearMe(referencePoint: office, radiusKm: searchRadiusKm)
    try finder.printPlaces(in: Data(placesJSON.utf8))
} catch{
    print("Error: \(error)")
}

