import SwiftUI

struct EscapePuzzleView: View {
    @EnvironmentObject private var viewModel: DogEscapeViewModel

    var body: some View {
        let state = viewModel.uiState
        let equippedOutfitEmoji = LevelRepository.outfits
            .first(where: { $0.id == state.pet.equippedOutfitId })?.emoji ?? "🐶"
        let equippedTrailEmoji = LevelRepository.trails
            .first(where: { $0.id == state.pet.equippedTrailId })?.emoji ?? "🐾"
        let currentLevel = LevelRepository.levels[state.currentLevelIndex]
        let hasNext = state.currentLevelIndex < LevelRepository.levels.count - 1

        ScrollView {
            VStack(spacing: 10) {
                // Level Selector
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(LevelRepository.levels.enumerated()), id: \.offset) { idx, lvl in
                            let unlocked = idx < state.unlockedLevelCount
                            let selected = idx == state.currentLevelIndex
                            Button {
                                if unlocked { viewModel.loadLevel(idx) }
                            } label: {
                                Text(unlocked ? "Màn \(lvl.number)" : "🔒 \(lvl.number)")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(
                                        selected ? .white : (unlocked ? .deepBrown : .mutedBrown.opacity(0.6))
                                    )
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(
                                        selected ? Color.warmOrange :
                                        (unlocked ? Color(hex: 0xEDE0D4) : Color(hex: 0xEDE0D4).opacity(0.55))
                                    )
                                    .clipShape(Capsule())
                            }
                            .disabled(!unlocked)
                        }
                    }
                    .padding(.horizontal, 4)
                }

                // Status Banner
                HStack {
                    Text(state.statusBanner)
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.deepBrown)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Button {
                        viewModel.loadLevel(state.currentLevelIndex)
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.warmOrange)
                            .frame(width: 32, height: 32)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(Color.softPeach)
                .cornerRadius(12)

                // Maze Grid with Swipe Gesture
                VStack(spacing: 3) {
                    ForEach(Array(state.grid.enumerated()), id: \.offset) { r, rowCells in
                        HStack(spacing: 3) {
                            ForEach(Array(rowCells.enumerated()), id: \.offset) { c, cell in
                                let pos = GridPos(row: r, col: c)
                                let isDog = state.dogPos == pos
                                let guardHere = state.guards.first(where: { $0.pos == pos })
                                let hasCoin = state.coinsOnBoard.contains(pos)
                                let inTrail = state.trailHistory.contains(pos) && !isDog

                                let bgColor: Color = {
                                    switch cell {
                                    case .wall: return Color(hex: 0x6D594B)
                                    case .exit: return Color(hex: 0xB7F0D4)
                                    case .trap: return Color(hex: 0xFFD6D6)
                                    case .empty: return Color(hex: 0xFFFCF8)
                                    }
                                }()

                                ZStack {
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(bgColor)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 6)
                                                .stroke(
                                                    isDog ? Color.warmOrange : Color(hex: 0xE0D5C8),
                                                    lineWidth: isDog ? 2 : 0.6
                                                )
                                        )

                                    if isDog {
                                        Text(equippedOutfitEmoji)
                                            .font(.system(size: 20))
                                    } else if let g = guardHere {
                                        Text(g.distractedTicks > 0 ? "😵" : "👮")
                                            .font(.system(size: 19))
                                    } else if cell == .exit {
                                        Text("🚪").font(.system(size: 18))
                                    } else if cell == .trap {
                                        Text("⚠️").font(.system(size: 16))
                                    } else if hasCoin {
                                        Text("🦴").font(.system(size: 16))
                                    } else if inTrail {
                                        Text(equippedTrailEmoji).font(.system(size: 11))
                                    }
                                }
                                .aspectRatio(1, contentMode: .fit)
                            }
                        }
                    }
                }
                .padding(8)
                .background(Color(hex: 0xF6EFE7))
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
                .frame(maxWidth: 320)
                .highPriorityGesture(
                    DragGesture(minimumDistance: 15)
                        .onEnded { value in
                            let dx = value.translation.width
                            let dy = value.translation.height
                            if abs(dx) > abs(dy) {
                                if dx > 15 { viewModel.moveDog(dRow: 0, dCol: 1) }
                                else if dx < -15 { viewModel.moveDog(dRow: 0, dCol: -1) }
                            } else {
                                if dy > 15 { viewModel.moveDog(dRow: 1, dCol: 0) }
                                else if dy < -15 { viewModel.moveDog(dRow: -1, dCol: 0) }
                            }
                        }
                )

                // Power-Ups Row
                HStack(spacing: 8) {
                    PowerUpButton(
                        emoji: "🦴",
                        title: "Phá tường",
                        count: state.monetization.boneSmashCount,
                        color: .warmOrange
                    ) {
                        viewModel.usePowerUp(.boneSmash)
                    }
                    PowerUpButton(
                        emoji: "🧸",
                        title: "Đánh lạc hướng",
                        count: state.monetization.chewToyCount,
                        color: .skyBlue
                    ) {
                        viewModel.usePowerUp(.chewToy)
                    }
                    PowerUpButton(
                        emoji: "⚡",
                        title: "Dịch chuyển",
                        count: state.monetization.teleportCount,
                        color: .mintGreen
                    ) {
                        viewModel.usePowerUp(.teleport)
                    }
                }

                // D-Pad Controls
                Text("Vuốt trên bản đồ hoặc bấm phím để di chuyển")
                    .font(.caption.weight(.medium))
                    .foregroundColor(.mutedBrown)
                    .padding(.top, 2)

                VStack(spacing: 4) {
                    DPadButton(systemName: "chevron.up") {
                        viewModel.moveDog(dRow: -1, dCol: 0)
                    }
                    HStack(spacing: 24) {
                        DPadButton(systemName: "chevron.left") {
                            viewModel.moveDog(dRow: 0, dCol: -1)
                        }
                        DPadButton(systemName: "chevron.right") {
                            viewModel.moveDog(dRow: 0, dCol: 1)
                        }
                    }
                    DPadButton(systemName: "chevron.down") {
                        viewModel.moveDog(dRow: 1, dCol: 0)
                    }
                }
                .padding(.bottom, 12)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .background(Color.creamBg)
        // Win Dialog
        .alert("🎉 Giải cứu thành công!", isPresented: Binding(
            get: { viewModel.uiState.puzzleStatus == .won },
            set: { _ in }
        )) {
            Button(hasNext ? "Màn tiếp theo" : "Đi chăm cún") {
                if hasNext {
                    viewModel.loadLevel(state.currentLevelIndex + 1)
                } else {
                    viewModel.selectTab(.petCare)
                }
            }
            Button("Chăm cún ngay", role: .cancel) {
                viewModel.selectTab(.petCare)
            }
        } message: {
            Text("Bé \(currentLevel.rewardDogName) (\(currentLevel.rewardDogBreed)) đã được đưa về trạm an toàn! Hãy sang mục Chăm cún để tắm rửa và cho bé ăn nhé.")
        }
        // Caught Dialog
        .alert("🚨 Ôi không, bị bắt rồi!", isPresented: Binding(
            get: { viewModel.uiState.puzzleStatus == .caught },
            set: { _ in }
        )) {
            Button(
                (state.monetization.noAdsPurchased || state.monetization.pawClubActive)
                ? "Hồi sinh miễn phí"
                : "Xem Ads hồi sinh"
            ) {
                viewModel.requestRevive()
            }
            Button("Chơi lại màn", role: .cancel) {
                viewModel.loadLevel(state.currentLevelIndex)
            }
        } message: {
            Text(state.statusBanner)
        }
    }
}

private struct PowerUpButton: View {
    let emoji: String
    let title: String
    let count: Int
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Text("\(emoji) (\(count))")
                    .font(.system(size: 14, weight: .bold))
                Text(title)
                    .font(.system(size: 11))
                    .lineLimit(1)
            }
            .foregroundColor(color)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .padding(.horizontal, 4)
            .background(color.opacity(0.14))
            .cornerRadius(12)
        }
    }
}

private struct DPadButton: View {
    let systemName: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.warmOrange)
                .frame(width: 44, height: 44)
                .background(Color.softPeach)
                .clipShape(Circle())
                .shadow(color: Color.black.opacity(0.06), radius: 2, x: 0, y: 1)
        }
    }
}
