import Foundation

struct CarbonRecord: Codable, Identifiable, Equatable {
    let id: String
    var date: Date
    var carbonSaved: Double // saved CO2 in kg
    var carbonEmitted: Double // actual footprint in kg
}
