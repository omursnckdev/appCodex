import SwiftUI

struct CustomTextField: View {
    let placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    var keyboardType: UIKeyboardType = .default

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.small) {
            if isSecure {
                SecureField(placeholder, text: $text)
                    .font(Theme.Fonts.body)
                    .padding()
                    .background(Theme.Colors.secondaryBackground)
                    .cornerRadius(Theme.CornerRadius.medium)
                    .keyboardType(keyboardType)
            } else {
                TextField(placeholder, text: $text)
                    .font(Theme.Fonts.body)
                    .padding()
                    .background(Theme.Colors.secondaryBackground)
                    .cornerRadius(Theme.CornerRadius.medium)
                    .keyboardType(keyboardType)
                    .autocapitalization(.none)
            }
        }
    }
}
