import Foundation

enum AppTab: String, CaseIterable, Identifiable {
    case escape = "Giải đố"
    case petCare = "Chăm cún"
    case customize = "Tùy chỉnh"
    case shop = "Cửa hàng"

    var id: String { rawValue }
    var label: String { rawValue }

    var systemImage: String {
        switch self {
        case .escape: return "play.fill"
        case .petCare: return "heart.fill"
        case .customize: return "face.smiling.fill"
        case .shop: return "cart.fill"
        }
    }
}

enum CellType: Equatable {
    case empty
    case wall
    case exit
    case trap
}

struct GridPos: Hashable, Equatable {
    let row: Int
    let col: Int
}

struct GuardEntity: Identifiable, Equatable {
    let id: Int
    let waypoints: [GridPos]
    var currentIndex: Int = 0
    var direction: Int = 1
    var distractedTicks: Int = 0

    var pos: GridPos {
        waypoints[currentIndex]
    }
}

enum PowerUpType {
    case boneSmash
    case chewToy
    case teleport

    var title: String {
        switch self {
        case .boneSmash: return "Bone Power"
        case .chewToy: return "Chew Toy"
        case .teleport: return "Teleport"
        }
    }

    var description: String {
        switch self {
        case .boneSmash: return "Phá tường cạnh bên"
        case .chewToy: return "Đánh lạc hướng bảo vệ"
        case .teleport: return "Dịch chuyển về gần cửa"
        }
    }
}

struct PuzzleLevel {
    let number: Int
    let title: String
    let rows: Int
    let cols: Int
    let grid: [[CellType]]
    let startPos: GridPos
    let exitPos: GridPos
    let initialGuards: [GuardEntity]
    let initialCoins: Set<GridPos>
    let rewardDogName: String
    let rewardDogBreed: String
}

enum PuzzleStatus: Equatable {
    case playing
    case won
    case caught
}

struct DogOutfit: Identifiable {
    let id: String
    let name: String
    let emoji: String
    let cost: Int
    var pawClubFree: Bool = false
}

struct TrailEffect: Identifiable {
    let id: String
    let name: String
    let emoji: String
    let cost: Int
}

struct PetState {
    var name: String = "Bông"
    var breed: String = "Golden Puppy"
    var cleanliness: Int = 35
    var hunger: Int = 50
    var happiness: Int = 55
    var equippedOutfitId: String = "none"
    var equippedTrailId: String = "paw"
    var rescuedDogs: [String] = ["Bông (Golden Puppy)"]

    var isHealthyAndHappy: Bool {
        cleanliness >= 75 && hunger >= 75 && happiness >= 75
    }
}

struct MonetizationState {
    var coins: Int = 150
    var boneSmashCount: Int = 2
    var chewToyCount: Int = 2
    var teleportCount: Int = 1
    var noAdsPurchased: Bool = false
    var pawClubActive: Bool = false
    var dailyBonusClaimed: Bool = false
    var unlockedOutfitIds: Set<String> = ["none"]
    var unlockedTrailIds: Set<String> = ["paw"]
}

struct DogEscapeUiState {
    var activeTab: AppTab = .escape
    var currentLevelIndex: Int = 0
    var unlockedLevelCount: Int = 1
    var grid: [[CellType]] = []
    var dogPos: GridPos = GridPos(row: 0, col: 0)
    var exitPos: GridPos = GridPos(row: 0, col: 0)
    var guards: [GuardEntity] = []
    var coinsOnBoard: Set<GridPos> = []
    var trailHistory: [GridPos] = []
    var puzzleStatus: PuzzleStatus = .playing
    var statusBanner: String = ""
    var pet: PetState = PetState()
    var monetization: MonetizationState = MonetizationState()
    var showSimulatedAdDialog: Bool = false
    var pendingAdRewardAction: String? = nil
}
