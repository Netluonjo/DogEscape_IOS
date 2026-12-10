import SwiftUI

struct CustomizeView: View {
    @EnvironmentObject private var viewModel: DogEscapeViewModel

    var body: some View {
        let state = viewModel.uiState

        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text("🎀 Trang phục & Phụ kiện")
                    .font(.headline.weight(.bold))
                    .foregroundColor(.deepBrown)

                ForEach(LevelRepository.outfits) { outfit in
                    let unlocked = state.monetization.unlockedOutfitIds.contains(outfit.id) ||
                        (outfit.pawClubFree && state.monetization.pawClubActive)
                    let equipped = state.pet.equippedOutfitId == outfit.id
                    let canAfford = state.monetization.coins >= outfit.cost

                    let subtitle: String = {
                        if equipped { return "Đang trang bị" }
                        if unlocked { return "Đã sở hữu" }
                        if outfit.pawClubFree { return "Giá: \(outfit.cost) xu (Miễn phí với Paw Club)" }
                        return "Giá: \(outfit.cost) xu"
                    }()

                    let actionLabel: String = {
                        if equipped { return "Đang dùng" }
                        if unlocked { return "Trang bị" }
                        return "Mở khóa"
                    }()

                    CustomizeItemCard(
                        emoji: outfit.emoji,
                        title: outfit.name,
                        subtitle: subtitle,
                        actionLabel: actionLabel,
                        highlighted: equipped,
                        enabled: !equipped && (unlocked || canAfford)
                    ) {
                        viewModel.selectOrUnlockOutfit(outfit.id)
                    }
                }

                Text("🐾 Hiệu ứng bước chạy (Trails)")
                    .font(.headline.weight(.bold))
                    .foregroundColor(.deepBrown)
                    .padding(.top, 12)

                ForEach(LevelRepository.trails) { trail in
                    let unlocked = state.monetization.unlockedTrailIds.contains(trail.id)
                    let equipped = state.pet.equippedTrailId == trail.id
                    let canAfford = state.monetization.coins >= trail.cost

                    let subtitle: String = {
                        if equipped { return "Đang trang bị" }
                        if unlocked { return "Đã sở hữu" }
                        return "Giá: \(trail.cost) xu"
                    }()

                    let actionLabel: String = {
                        if equipped { return "Đang dùng" }
                        if unlocked { return "Trang bị" }
                        return "Mở khóa"
                    }()

                    CustomizeItemCard(
                        emoji: trail.emoji,
                        title: trail.name,
                        subtitle: subtitle,
                        actionLabel: actionLabel,
                        highlighted: equipped,
                        enabled: !equipped && (unlocked || canAfford)
                    ) {
                        viewModel.selectOrUnlockTrail(trail.id)
                    }
                }
            }
            .padding(16)
        }
        .background(Color.creamBg)
    }
}

private struct CustomizeItemCard: View {
    let emoji: String
    let title: String
    let subtitle: String
    let actionLabel: String
    let highlighted: Bool
    let enabled: Bool
    let action: () -> Void

    var body: some View {
        HStack {
            HStack(spacing: 12) {
                Text(emoji).font(.system(size: 30))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.deepBrown)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.mutedBrown)
                }
            }

            Spacer()

            Button(action: action) {
                Text(actionLabel)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(
                        !enabled ? Color.gray.opacity(0.35) :
                        (highlighted ? Color.mintGreen : Color.warmOrange)
                    )
                    .clipShape(Capsule())
            }
            .disabled(!enabled)
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(highlighted ? Color.mintGreen : Color.clear, lineWidth: 2)
        )
    }
}
