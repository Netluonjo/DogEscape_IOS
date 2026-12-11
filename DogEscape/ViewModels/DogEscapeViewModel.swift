import Foundation
import Combine

@MainActor
final class DogEscapeViewModel: ObservableObject {
    @Published var uiState = DogEscapeUiState()
    private var patrolTimer: Timer?
    private var hasStartedMoveInLevel = false

    init() {
        loadLevel(0)
        startGuardPatrolLoop()
    }

    deinit {
        patrolTimer?.invalidate()
    }

    private func startGuardPatrolLoop() {
        patrolTimer = Timer.scheduledTimer(withTimeInterval: 0.65, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                if self.hasStartedMoveInLevel &&
                    self.uiState.activeTab == .escape &&
                    self.uiState.puzzleStatus == .playing &&
                    !self.uiState.showSimulatedAdDialog {
                    self.advanceGuards()
                }
            }
        }
    }

    func selectTab(_ tab: AppTab) {
        uiState.activeTab = tab
    }

    func loadLevel(_ index: Int) {
        let safeIndex = min(max(index, 0), LevelRepository.levels.count - 1)
        let level = LevelRepository.levels[safeIndex]
        hasStartedMoveInLevel = false
        uiState.currentLevelIndex = safeIndex
        uiState.grid = level.grid
        uiState.dogPos = level.startPos
        uiState.exitPos = level.exitPos
        uiState.guards = level.initialGuards
        uiState.coinsOnBoard = level.initialCoins
        uiState.trailHistory = [level.startPos]
        uiState.puzzleStatus = .playing
        uiState.statusBanner = "Màn \(level.number): \(level.title)"
    }

    func moveDog(dRow: Int, dCol: Int) {
        guard uiState.puzzleStatus == .playing else { return }
        hasStartedMoveInLevel = true

        let nextPos = GridPos(row: uiState.dogPos.row + dRow, col: uiState.dogPos.col + dCol)
        let grid = uiState.grid
        guard nextPos.row >= 0, nextPos.row < grid.count,
              nextPos.col >= 0, nextPos.col < grid[0].count else { return }

        let targetCell = grid[nextPos.row][nextPos.col]
        if targetCell == .wall { return }

        if targetCell == .trap {
            uiState.dogPos = nextPos
            uiState.puzzleStatus = .caught
            uiState.statusBanner = "Ôi! Cún vướng phải bẫy rồi!"
            return
        }

        let hitGuard = uiState.guards.contains { $0.pos == nextPos && $0.distractedTicks == 0 }
        if hitGuard {
            uiState.dogPos = nextPos
            uiState.puzzleStatus = .caught
            uiState.statusBanner = "Bị bảo vệ phát hiện mất rồi!"
            return
        }

        var earnedCoins = 0
        var remainingCoins = uiState.coinsOnBoard
        if remainingCoins.remove(nextPos) != nil {
            earnedCoins = 20
        }

        var updatedTrail = uiState.trailHistory + [nextPos]
        if updatedTrail.count > 10 {
            updatedTrail = Array(updatedTrail.suffix(10))
        }

        if targetCell == .exit {
            let level = LevelRepository.levels[uiState.currentLevelIndex]
            let dogEntry = "\(level.rewardDogName) (\(level.rewardDogBreed))"
            let isNewRescue = !uiState.pet.rescuedDogs.contains(dogEntry)
            let completionBonus = 50 + earnedCoins

            let newUnlocked = max(
                uiState.unlockedLevelCount,
                min(uiState.currentLevelIndex + 2, LevelRepository.levels.count)
            )
            if isNewRescue {
                uiState.pet.name = level.rewardDogName
                uiState.pet.breed = level.rewardDogBreed
                uiState.pet.cleanliness = 30
                uiState.pet.hunger = 45
                uiState.pet.happiness = 50
                uiState.pet.rescuedDogs.append(dogEntry)
            }
            uiState.dogPos = nextPos
            uiState.coinsOnBoard = remainingCoins
            uiState.trailHistory = updatedTrail
            uiState.puzzleStatus = .won
            uiState.unlockedLevelCount = newUnlocked
            uiState.monetization.coins += completionBonus
            uiState.statusBanner = isNewRescue
                ? "Tuyệt vời! Bạn đã giải cứu bé \(level.rewardDogName) (+\(completionBonus) xu)"
                : "Hoàn thành màn \(level.number)! (+\(completionBonus) xu)"
            return
        }

        uiState.dogPos = nextPos
        uiState.coinsOnBoard = remainingCoins
        uiState.trailHistory = updatedTrail
        uiState.monetization.coins += earnedCoins
    }

    private func advanceGuards() {
        var updatedGuards: [GuardEntity] = []
        for var guardEntity in uiState.guards {
            if guardEntity.distractedTicks > 0 {
                guardEntity.distractedTicks -= 1
            } else if guardEntity.waypoints.count > 1 {
                var nextIdx = guardEntity.currentIndex + guardEntity.direction
                var nextDir = guardEntity.direction
                if nextIdx >= guardEntity.waypoints.count || nextIdx < 0 {
                    nextDir = -guardEntity.direction
                    nextIdx = guardEntity.currentIndex + nextDir
                }
                guardEntity.currentIndex = nextIdx
                guardEntity.direction = nextDir
            }
            updatedGuards.append(guardEntity)
        }

        let caught = updatedGuards.contains { $0.pos == uiState.dogPos && $0.distractedTicks == 0 }
        uiState.guards = updatedGuards
        if caught {
            uiState.puzzleStatus = .caught
            uiState.statusBanner = "Bảo vệ đã bắt kịp cún!"
        }
    }

    func usePowerUp(_ type: PowerUpType) {
        guard uiState.puzzleStatus == .playing else { return }
        hasStartedMoveInLevel = true

        switch type {
        case .boneSmash:
            if uiState.monetization.boneSmashCount <= 0 {
                uiState.statusBanner = "Hết Bone Power! Hãy mua thêm ở Cửa hàng."
                return
            }
            guard let innerWall = findSmashableWall(
                grid: uiState.grid,
                dogPos: uiState.dogPos,
                exitPos: uiState.exitPos
            ) else {
                uiState.statusBanner = "Không có tường bên trong nào cạnh cún để phá!"
                return
            }
            uiState.grid[innerWall.row][innerWall.col] = .empty
            uiState.monetization.boneSmashCount -= 1
            uiState.statusBanner = "Đã dùng Bone Power phá vỡ bức tường!"

        case .chewToy:
            if uiState.monetization.chewToyCount <= 0 {
                uiState.statusBanner = "Hết Chew Toy! Hãy mua thêm ở Cửa hàng."
                return
            }
            uiState.guards = uiState.guards.map {
                var g = $0
                g.distractedTicks = 8
                return g
            }
            uiState.monetization.chewToyCount -= 1
            uiState.statusBanner = "Chew Toy! Bảo vệ bị đánh lạc hướng trong 5 giây!"

        case .teleport:
            if uiState.monetization.teleportCount <= 0 {
                uiState.statusBanner = "Hết Teleport! Hãy mua thêm ở Cửa hàng."
                return
            }
            if let safeCell = findClosestSafeCellToExit(
                grid: uiState.grid,
                exitPos: uiState.exitPos,
                guards: uiState.guards
            ) {
                uiState.dogPos = safeCell
                var trail = uiState.trailHistory + [safeCell]
                if trail.count > 10 {
                    trail = Array(trail.suffix(10))
                }
                uiState.trailHistory = trail
                uiState.monetization.teleportCount -= 1
                uiState.statusBanner = "Teleport! Cún đã dịch chuyển tới gần cửa thoát!"
            }
        }
    }

    private func manhattanDistance(_ a: GridPos, _ b: GridPos) -> Int {
        abs(a.row - b.row) + abs(a.col - b.col)
    }

    private func findSmashableWall(grid: [[CellType]], dogPos: GridPos, exitPos: GridPos) -> GridPos? {
        let dirs = [
            GridPos(row: -1, col: 0),
            GridPos(row: 1, col: 0),
            GridPos(row: 0, col: -1),
            GridPos(row: 0, col: 1)
        ]
        var candidates: [GridPos] = []
        for dir in dirs {
            let pos = GridPos(row: dogPos.row + dir.row, col: dogPos.col + dir.col)
            if pos.row >= 1 && pos.row < grid.count - 1 &&
                pos.col >= 1 && pos.col < grid[0].count - 1 &&
                grid[pos.row][pos.col] == .wall {
                candidates.append(pos)
            }
        }
        return candidates.min { a, b in
            manhattanDistance(a, exitPos) < manhattanDistance(b, exitPos)
        }
    }

    private func findClosestSafeCellToExit(
        grid: [[CellType]],
        exitPos: GridPos,
        guards: [GuardEntity]
    ) -> GridPos? {
        let guardPositions = Set(guards.map { $0.pos })
        var candidates: [GridPos] = []
        for r in grid.indices {
            for c in grid[r].indices {
                let pos = GridPos(row: r, col: c)
                if grid[r][c] == .empty && !guardPositions.contains(pos) {
                    candidates.append(pos)
                }
            }
        }
        return candidates.min { a, b in
            manhattanDistance(a, exitPos) < manhattanDistance(b, exitPos)
        }
    }

    // MARK: - Revive & Ads simulation
    func requestRevive() {
        if uiState.monetization.noAdsPurchased || uiState.monetization.pawClubActive {
            performRevive()
        } else {
            uiState.showSimulatedAdDialog = true
            uiState.pendingAdRewardAction = "REVIVE"
        }
    }

    func requestFreeCoinsByAd() {
        if uiState.monetization.noAdsPurchased || uiState.monetization.pawClubActive {
            uiState.monetization.coins += 100
            uiState.statusBanner = "Nhận miễn phí +100 xu (đặc quyền No Ads)!"
        } else {
            uiState.showSimulatedAdDialog = true
            uiState.pendingAdRewardAction = "COINS"
        }
    }

    func completeSimulatedAd() {
        let action = uiState.pendingAdRewardAction
        uiState.showSimulatedAdDialog = false
        uiState.pendingAdRewardAction = nil
        if action == "REVIVE" {
            performRevive()
        } else if action == "COINS" {
            uiState.monetization.coins += 100
            uiState.statusBanner = "Đã xem xong quảng cáo thưởng: +100 xu!"
        }
    }

    func dismissSimulatedAd() {
        uiState.showSimulatedAdDialog = false
        uiState.pendingAdRewardAction = nil
    }

    private func performRevive() {
        let level = LevelRepository.levels[uiState.currentLevelIndex]
        uiState.dogPos = level.startPos
        uiState.guards = uiState.guards.map {
            var g = $0
            g.distractedTicks = 5
            return g
        }
        uiState.puzzleStatus = .playing
        uiState.statusBanner = "Đã hồi sinh! Bảo vệ tạm dừng để cún chạy thoát."
    }

    // MARK: - Pet Care actions
    func renamePet(_ newName: String) {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            uiState.pet.name = trimmed
        }
    }

    func feedPet() {
        uiState.pet.hunger = min(uiState.pet.hunger + 25, 100)
        uiState.pet.happiness = min(uiState.pet.happiness + 10, 100)
    }

    func bathePet() {
        uiState.pet.cleanliness = min(uiState.pet.cleanliness + 30, 100)
        uiState.pet.happiness = min(uiState.pet.happiness + 10, 100)
    }

    func petDog() {
        uiState.pet.happiness = min(uiState.pet.happiness + 20, 100)
    }

    func playToy() {
        uiState.pet.happiness = min(uiState.pet.happiness + 25, 100)
        uiState.pet.hunger = max(uiState.pet.hunger - 5, 0)
        uiState.monetization.coins += 10
    }

    // MARK: - Customization
    func selectOrUnlockOutfit(_ outfitId: String) {
        guard let outfit = LevelRepository.outfits.first(where: { $0.id == outfitId }) else { return }
        let alreadyUnlocked = uiState.monetization.unlockedOutfitIds.contains(outfit.id) ||
            (outfit.pawClubFree && uiState.monetization.pawClubActive)

        if alreadyUnlocked {
            uiState.pet.equippedOutfitId = outfit.id
            uiState.monetization.unlockedOutfitIds.insert(outfit.id)
        } else if uiState.monetization.coins >= outfit.cost {
            uiState.pet.equippedOutfitId = outfit.id
            uiState.monetization.coins -= outfit.cost
            uiState.monetization.unlockedOutfitIds.insert(outfit.id)
        }
    }

    func selectOrUnlockTrail(_ trailId: String) {
        guard let trail = LevelRepository.trails.first(where: { $0.id == trailId }) else { return }
        if uiState.monetization.unlockedTrailIds.contains(trail.id) {
            uiState.pet.equippedTrailId = trail.id
        } else if uiState.monetization.coins >= trail.cost {
            uiState.pet.equippedTrailId = trail.id
            uiState.monetization.coins -= trail.cost
            uiState.monetization.unlockedTrailIds.insert(trail.id)
        }
    }

    // MARK: - Shop & Paw Club (Simulated IAP / Subscription)
    func purchaseNoAds() {
        uiState.monetization.noAdsPurchased = true
        uiState.statusBanner = "Đã kích hoạt gói No Ads (Mô phỏng IAP)!"
    }

    func togglePawClub() {
        let activating = !uiState.monetization.pawClubActive
        uiState.monetization.pawClubActive = activating
        if activating {
            uiState.monetization.coins += 200
            uiState.monetization.unlockedOutfitIds.insert("crown")
            uiState.statusBanner = "Chào mừng đến Paw Club VIP! (+200 xu & mở khóa Vương miện)"
        } else {
            uiState.statusBanner = "Đã hủy gia hạn Paw Club (Mô phỏng)"
        }
    }

    func claimPawClubDaily() {
        guard uiState.monetization.pawClubActive && !uiState.monetization.dailyBonusClaimed else { return }
        uiState.monetization.coins += 200
        uiState.monetization.boneSmashCount += 1
        uiState.monetization.dailyBonusClaimed = true
    }

    func buyPowerUpBundle(costCoins: Int, bones: Int, toys: Int, teleports: Int) {
        guard uiState.monetization.coins >= costCoins else { return }
        uiState.monetization.coins -= costCoins
        uiState.monetization.boneSmashCount += bones
        uiState.monetization.chewToyCount += toys
        uiState.monetization.teleportCount += teleports
    }

    func buySimulatedStarterPack() {
        uiState.monetization.coins += 500
        uiState.monetization.boneSmashCount += 3
        uiState.monetization.chewToyCount += 3
        uiState.monetization.teleportCount += 2
    }
}
