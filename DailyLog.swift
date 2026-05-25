import Foundation
import SwiftData
import CoreLocation

@Model
final class DailyLog: Identifiable {
    @Attribute(.unique) var id: UUID
    var date: Date
    
    // Coffee details
    var cafeName: String?
    var cafeAddress: String?
    var latitude: Double?
    var longitude: Double?
    var coffeeDrink: String?
    var rating: Int // 0 to 5 (0 means no rating / coffee details)
    
    // OOTD details
    @Attribute(.externalStorage) var ootdImageData: Data?
    var ootdTags: [String] = []
    
    // Mood details
    var moodEmoji: String
    var moodNote: String
    
    var coordinate: CLLocationCoordinate2D? {
        guard let lat = latitude, let lon = longitude else { return nil }
        return CLLocationCoordinate2D(latitude: lat, longitude: lon)
    }
    
    var hasCoffeeInfo: Bool {
        return cafeName != nil && !(cafeName?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
    }
    
    var hasOOTDInfo: Bool {
        return ootdImageData != nil
    }
    
    init(
        id: UUID = UUID(),
        date: Date = Date(),
        cafeName: String? = nil,
        cafeAddress: String? = nil,
        latitude: Double? = nil,
        longitude: Double? = nil,
        coffeeDrink: String? = nil,
        rating: Int = 0,
        ootdImageData: Data? = nil,
        ootdTags: [String] = [],
        moodEmoji: String = "😊",
        moodNote: String = ""
    ) {
        self.id = id
        self.date = date
        self.cafeName = cafeName
        self.cafeAddress = cafeAddress
        self.latitude = latitude
        self.longitude = longitude
        self.coffeeDrink = coffeeDrink
        self.rating = rating
        self.ootdImageData = ootdImageData
        self.ootdTags = ootdTags
        self.moodEmoji = moodEmoji
        self.moodNote = moodNote
    }
}
