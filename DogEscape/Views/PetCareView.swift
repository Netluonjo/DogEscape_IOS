import SwiftUI

struct PetCareView: View {
    @EnvironmentObject private var viewModel: DogEscapeViewModel
    @State private var showRenameDialog = false
    @State private var tempName = ""
    @State private var feedbackText = "Chăm sóc cún hằng ngày — không áp lực thời gian 💛"

    var body: some View {
        let pet = viewModel.uiState.pet
        let outfitEmoji = LevelRepository.outfits.first(where: { $0.id == pet.equippedOutfitId })?.emoji ?? "🐶"

        ScrollView {
            VStack(spacing: 16) {
                // Pet Showcase Card
                VStack(spacing: 12) {
                    HStack(spacing: 6) {
                        Text(pet.name)
                            .font(.title2.weight(.bold))
                            .foregroundColor(.deepBrown)
                        Button {
                            tempName = pet.name
                            showRenameDialog = true
                        } label: {
                            Image(systemName: "pencil")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.warmOrange)
                        }
                    }

                    Text(pet.breed)
                        .font(.subheadline)
                        .foregroundColor(.mutedBrown)

                    ZStack {
                        Circle()
                            .fill(pet.cleanliness < 50 ? Color(hex: 0xE7D8C9) : Color.softPeach)
                            .frame(width: 130, height: 130)

                        VStack(spacing: 4) {
                            Text(outfitEmoji == "🐶" ? "🐶" : "🐶\(outfitEmoji)")
                                .font(.system(size: outfitEmoji == "🐶" ? 58 : 44))

                            if pet.cleanliness < 50 {
                                Text("🫧 Cần tắm")
                                    .font(.caption)
                                    .foregroundColor(Color(hex: 0x6D594B))
                            } else if pet.isHealthyAndHappy {
                                Text("✨ Rất vui vẻ!")
                                    .font(.caption.weight(.bold))
                                    .foregroundColor(.mintGreen)
                            }
                        }
                    }
                    .padding(.vertical, 4)

                    Text(feedbackText)
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.warmOrange)
                        .multilineTextAlignment(.center)
                }
                .padding(20)
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .cornerRadius(20)
                .shadow(color: Color.black.opacity(0.06), radius: 5, x: 0, y: 2)

                // Stat Bars
                VStack(spacing: 12) {
                    StatProgressRow(label: "🧼 Sạch sẽ", value: pet.cleanliness, color: .skyBlue)
                    StatProgressRow(label: "🍖 No bụng", value: pet.hunger, color: .warmAmber)
                    StatProgressRow(label: "💖 Vui vẻ", value: pet.happiness, color: .mintGreen)
                }
                .padding(16)
                .background(Color.white)
                .cornerRadius(16)

                // 4 Care Action Buttons
                VStack(spacing: 10) {
                    HStack(spacing: 10) {
                        CareActionButton(emoji: "🛁", label: "Tắm rửa", color: .skyBlue) {
                            viewModel.bathePet()
                            feedbackText = "Sạch thơm rồi! \(pet.name) thích mê 🫧"
                        }
                        CareActionButton(emoji: "🍖", label: "Cho ăn", color: .warmOrange) {
                            viewModel.feedPet()
                            feedbackText = "Ngon tuyệt! \(pet.name) đã ăn no 🦴"
                        }
                    }

                    HStack(spacing: 10) {
                        CareActionButton(emoji: "🤗", label: "Vuốt ve", color: Color(hex: 0xE95D8C)) {
                            viewModel.petDog()
                            feedbackText = "\(pet.name) vẫy đuôi hạnh phúc! 💕"
                        }
                        CareActionButton(emoji: "🎾", label: "Chơi đồ chơi", color: .mintGreen) {
                            viewModel.playToy()
                            feedbackText = "Chơi vui quá! (+10 xu thưởng) 🎾"
                        }
                    }
                }

                // Rescued Dogs Shelter List
                VStack(alignment: .leading, spacing: 6) {
                    Text("🏠 Trạm cứu hộ (\(pet.rescuedDogs.count) bé đã nhận nuôi)")
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(.deepBrown)
                    ForEach(pet.rescuedDogs, id: \.self) { dog in
                        Text("• \(dog)")
                            .font(.caption)
                            .foregroundColor(.deepBrown)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.softPeach)
                .cornerRadius(16)
            }
            .padding(16)
        }
        .background(Color.creamBg)
        .alert("Đặt tên cho cún", isPresented: $showRenameDialog) {
            TextField("Tên mới", text: $tempName)
            Button("Lưu") {
                viewModel.renamePet(tempName)
            }
            Button("Hủy", role: .cancel) {}
        }
    }
}

private struct StatProgressRow: View {
    let label: String
    let value: Int
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            HStack {
                Text(label)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.deepBrown)
                Spacer()
                Text("\(value)%")
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(color)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(color.opacity(0.18))
                        .frame(height: 8)
                    Capsule()
                        .fill(color)
                        .frame(width: geo.size.width * CGFloat(min(max(value, 0), 100)) / 100.0, height: 8)
                }
            }
            .frame(height: 8)
        }
    }
}

private struct CareActionButton: View {
    let emoji: String
    let label: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(emoji).font(.system(size: 18))
                Text(label).font(.system(size: 14, weight: .bold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(color)
            .cornerRadius(14)
        }
    }
}
