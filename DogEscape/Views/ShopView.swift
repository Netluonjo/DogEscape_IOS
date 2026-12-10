import SwiftUI

struct ShopView: View {
    @EnvironmentObject private var viewModel: DogEscapeViewModel

    var body: some View {
        let monetization = viewModel.uiState.monetization

        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("💎 Cửa hàng & Gói Paw Club (Mô phỏng IAP)")
                    .font(.headline.weight(.bold))
                    .foregroundColor(.deepBrown)

                // Paw Club Subscription Card
                VStack(alignment: .leading, spacing: 8) {
                    Text("👑 PAW CLUB VIP (Tự động gia hạn)")
                        .font(.system(size: 17, weight: .heavy))
                        .foregroundColor(.deepBrown)

                    Text("• Tắt quảng cáo bắt buộc & hồi sinh miễn phí\n• Mở khóa miễn phí Vương miện VIP\n• Nhận +200 xu & 1 Bone Power mỗi ngày")
                        .font(.caption)
                        .foregroundColor(.deepBrown)

                    HStack(spacing: 8) {
                        Button {
                            viewModel.togglePawClub()
                        } label: {
                            Text(monetization.pawClubActive ? "Đang kích hoạt (Hủy)" : "Đăng ký 99.000đ/tuần")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(monetization.pawClubActive ? Color(hex: 0x8D7B68) : Color.warmOrange)
                                .clipShape(Capsule())
                        }

                        if monetization.pawClubActive {
                            Button {
                                viewModel.claimPawClubDaily()
                            } label: {
                                Text(monetization.dailyBonusClaimed ? "Đã nhận hôm nay" : "Nhận quà ngày")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(monetization.dailyBonusClaimed ? .gray : .warmOrange)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 10)
                                    .overlay(
                                        Capsule()
                                            .stroke(monetization.dailyBonusClaimed ? Color.gray.opacity(0.4) : Color.warmOrange, lineWidth: 1)
                                    )
                            }
                            .disabled(monetization.dailyBonusClaimed)
                        }
                    }
                    .padding(.top, 2)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(hex: 0xFFF3D6))
                .cornerRadius(18)
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color.warmAmber, lineWidth: 2)
                )

                // No Ads IAP Card
                ShopOfferCard(
                    emoji: "🚫",
                    title: "Gói No Ads Vĩnh Viễn",
                    description: "Loại bỏ quảng cáo xen kẽ và hồi sinh không cần xem Ads.",
                    buttonText: monetization.noAdsPurchased ? "Đã sở hữu" : "Mua 49.000đ (Demo)",
                    buttonColor: .skyBlue,
                    enabled: !monetization.noAdsPurchased
                ) {
                    viewModel.purchaseNoAds()
                }

                // Starter Bundle
                ShopOfferCard(
                    emoji: "🎁",
                    title: "Gói Tân Thủ (Starter Bundle)",
                    description: "Nhận +500 xu, 3 Bone Power, 3 Chew Toy, 2 Teleport.",
                    buttonText: "Nhận gói 69.000đ (Demo)",
                    buttonColor: .warmOrange,
                    enabled: true
                ) {
                    viewModel.buySimulatedStarterPack()
                }

                // Power-Up Pack
                ShopOfferCard(
                    emoji: "🧰",
                    title: "Túi Power-Up (Đổi bằng xu)",
                    description: "Đổi 120 xu lấy 2 Bone Power + 2 Chew Toy + 1 Teleport.",
                    buttonText: "Đổi 120 xu",
                    buttonColor: .mintGreen,
                    enabled: monetization.coins >= 120
                ) {
                    viewModel.buyPowerUpBundle(costCoins: 120, bones: 2, toys: 2, teleports: 1)
                }

                // Rewarded Ad Card
                ShopOfferCard(
                    emoji: "🎬",
                    title: "Quảng cáo thưởng (Rewarded Ad)",
                    description: "Xem quảng cáo ngắn mô phỏng để nhận ngay +100 xu.",
                    buttonText: (monetization.noAdsPurchased || monetization.pawClubActive)
                        ? "Nhận +100 xu (VIP)"
                        : "Xem Ads (+100 xu)",
                    buttonColor: Color(hex: 0x7B5EA7),
                    enabled: true
                ) {
                    viewModel.requestFreeCoinsByAd()
                }
            }
            .padding(16)
        }
        .background(Color.creamBg)
    }
}

private struct ShopOfferCard: View {
    let emoji: String
    let title: String
    let description: String
    let buttonText: String
    let buttonColor: Color
    let enabled: Bool
    let action: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            HStack(spacing: 12) {
                Text(emoji).font(.system(size: 30))
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.deepBrown)
                    Text(description)
                        .font(.caption)
                        .foregroundColor(.mutedBrown)
                }
            }

            Spacer(minLength: 4)

            Button(action: action) {
                Text(buttonText)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(enabled ? buttonColor : Color.gray.opacity(0.35))
                    .clipShape(Capsule())
            }
            .disabled(!enabled)
        }
        .padding(14)
        .background(Color.white)
        .cornerRadius(16)
    }
}
