import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var viewModel: DogEscapeViewModel

    var body: some View {
        let state = viewModel.uiState

        VStack(spacing: 0) {
            // Top Bar
            HStack {
                Text("🐾 Dog Escape")
                    .font(.title2.weight(.heavy))
                    .foregroundColor(.warmOrange)

                Spacer()

                HStack(spacing: 8) {
                    if state.monetization.pawClubActive {
                        BadgePill(text: "👑 VIP", bgColor: Color(hex: 0xFFE599))
                    } else if state.monetization.noAdsPurchased {
                        BadgePill(text: "🚫 No Ads", bgColor: Color(hex: 0xD6E8FF))
                    }
                    BadgePill(text: "🦴 \(state.monetization.coins)", bgColor: .softPeach)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white)
            .overlay(
                Rectangle()
                    .frame(height: 0.5)
                    .foregroundColor(Color.black.opacity(0.08)),
                alignment: .bottom
            )

            // Main Tab Content
            TabView(selection: Binding(
                get: { viewModel.uiState.activeTab },
                set: { viewModel.selectTab($0) }
            )) {
                EscapePuzzleView()
                    .tag(AppTab.escape)
                    .tabItem {
                        Label(AppTab.escape.label, systemImage: AppTab.escape.systemImage)
                    }

                PetCareView()
                    .tag(AppTab.petCare)
                    .tabItem {
                        Label(AppTab.petCare.label, systemImage: AppTab.petCare.systemImage)
                    }

                CustomizeView()
                    .tag(AppTab.customize)
                    .tabItem {
                        Label(AppTab.customize.label, systemImage: AppTab.customize.systemImage)
                    }

                ShopView()
                    .tag(AppTab.shop)
                    .tabItem {
                        Label(AppTab.shop.label, systemImage: AppTab.shop.systemImage)
                    }
            }
            .tint(.warmOrange)
        }
        .background(Color.creamBg.ignoresSafeArea())
        .alert("🎬 Quảng cáo thưởng (Mô phỏng)", isPresented: Binding(
            get: { viewModel.uiState.showSimulatedAdDialog },
            set: { if !$0 { viewModel.dismissSimulatedAd() } }
        )) {
            Button("Hoàn tất & Nhận thưởng") {
                viewModel.completeSimulatedAd()
            }
            Button("Đóng", role: .cancel) {
                viewModel.dismissSimulatedAd()
            }
        } message: {
            Text("Đây là màn hình mô phỏng Rewarded Ad (AdMob/AppLovin). Bấm Hoàn tất để nhận thưởng.")
        }
    }
}

private struct BadgePill: View {
    let text: String
    let bgColor: Color

    var body: some View {
        Text(text)
            .font(.caption.weight(.bold))
            .foregroundColor(.deepBrown)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(bgColor)
            .cornerRadius(8)
    }
}
