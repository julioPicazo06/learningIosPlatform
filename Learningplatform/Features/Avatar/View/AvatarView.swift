import SwiftUI

struct AvatarView: View {
    let modelView: AvatarModelView
    var onSelect: (String) -> Void = { _ in }

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ScreenColumn {
            VStack(spacing: 12) {
                AvatarPortrait(
                    assetName: modelView.current.assetName,
                    size: 240,
                    plate: AvatarInk.plate(for: modelView.current.species)
                )
                HeadlineText(text: "\(modelView.current.species) \(modelView.current.name)")
                SupportingText(text: modelView.evolutionNote)
                SupportingText(text: "Elige lobo o gato. Las formas siguientes se ganan con experiencia.")
            }
            .frame(maxWidth: .infinity)

            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(modelView.choices) { choice in
                    Button {
                        onSelect(choice.id)
                    } label: {
                        choiceCard(choice)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func choiceCard(_ choice: AvatarChoice) -> some View {
        VStack(spacing: 12) {
            AvatarPortrait(
                assetName: choice.assetName,
                size: 150,
                plate: AvatarInk.plate(for: choice.species)
            )
            Text(choice.species)
                .font(AppTheme.headlineFont)
            if choice.isSelected {
                Image(systemName: "checkmark")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(AvatarInk.plate(for: choice.species))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(12)
    }
}
