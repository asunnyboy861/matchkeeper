import SwiftUI

enum DatingPlatform: String, CaseIterable, Identifiable, Codable {
    case bumble = "Bumble"
    case hinge = "Hinge"
    case coffeeMeetsBagel = "Coffee Meets Bagel"
    case tinder = "Tinder"
    case okCupid = "OkCupid"
    case plentyOfFish = "Plenty of Fish"
    
    var id: String { rawValue }
    
    var displayName: String { rawValue }
    
    var icon: String {
        switch self {
        case .bumble: return "bee.fill"
        case .hinge: return "heart.fill"
        case .coffeeMeetsBagel: return "cup.and.saucer.fill"
        case .tinder: return "flame.fill"
        case .okCupid: return "person.2.fill"
        case .plentyOfFish: return "fish.fill"
        }
    }
    
    var accentColor: Color {
        switch self {
        case .bumble: return .yellow
        case .hinge: return .blue
        case .coffeeMeetsBagel: return .brown
        case .tinder: return .red
        case .okCupid: return .pink
        case .plentyOfFish: return .teal
        }
    }
    
    var matchWindowHours: Double {
        switch self {
        case .bumble, .hinge, .coffeeMeetsBagel:
            return 24
        case .tinder, .okCupid, .plentyOfFish:
            return 24
        }
    }
    
    var hasCustomWindow: Bool {
        switch self {
        case .bumble, .hinge, .coffeeMeetsBagel:
            return false
        case .tinder, .okCupid, .plentyOfFish:
            return true
        }
    }
    
    var description: String {
        switch self {
        case .bumble: return "Women make the first move"
        case .hinge: return "Designed to be deleted"
        case .coffeeMeetsBagel: return "Quality over quantity"
        case .tinder: return "Swipe right to match"
        case .okCupid: return "Dating deserves better"
        case .plentyOfFish: return "Find your catch"
        }
    }
    
    static var sorted: [DatingPlatform] {
        return allCases.sorted { $0.displayName < $1.displayName }
    }
}
