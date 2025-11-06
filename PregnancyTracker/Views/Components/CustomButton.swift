import SwiftUI

struct CustomButton: View {
    let title: String
    let action: () -> Void
    var style: ButtonStyle = .primary
    var isLoading: Bool = false

    enum ButtonStyle {
        case primary
        case secondary
    }

    var body: some View {
        Button(action: action) {
            HStack {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: Theme.Colors.textPrimary))
                } else {
                    Text(title)
                }
            }
        }
        .disabled(isLoading)
        .modifier(style == .primary ? AnyViewModifier(PrimaryButtonModifier()) : AnyViewModifier(SecondaryButtonModifier()))
    }
}

struct PrimaryButtonModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(Theme.Fonts.headline)
            .foregroundColor(Theme.Colors.textPrimary)
            .padding()
            .frame(maxWidth: .infinity)
            .background(
                LinearGradient(
                    colors: [Theme.Colors.primaryPink, Theme.Colors.accentPeach],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(Theme.CornerRadius.medium)
            .shadow(color: Theme.Shadow.soft, radius: 4, x: 0, y: 2)
    }
}

struct SecondaryButtonModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(Theme.Fonts.headline)
            .foregroundColor(Theme.Colors.textPrimary)
            .padding()
            .frame(maxWidth: .infinity)
            .background(Theme.Colors.secondaryBackground)
            .cornerRadius(Theme.CornerRadius.medium)
    }
}

struct AnyViewModifier: ViewModifier {
    let modifier: any ViewModifier

    init<M: ViewModifier>(_ modifier: M) {
        self.modifier = modifier
    }

    func body(content: Content) -> some View {
        AnyView(modifier.modifier(content: content))
    }
}
