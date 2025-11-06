import SwiftUI

struct AuthenticationView: View {
    @State private var isSignUp = false

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Theme.Colors.primaryPink.opacity(0.3),
                    Theme.Colors.secondaryLavender.opacity(0.3),
                    Theme.Colors.accentPeach.opacity(0.3)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            if isSignUp {
                SignUpView(isSignUp: $isSignUp)
            } else {
                SignInView(isSignUp: $isSignUp)
            }
        }
    }
}

struct SignInView: View {
    @EnvironmentObject var authViewModel: AuthenticationViewModel
    @Binding var isSignUp: Bool

    @State private var email = ""
    @State private var password = ""

    var body: some View {
        VStack(spacing: Theme.Spacing.large) {
            Spacer()

            // App Icon/Logo
            VStack(spacing: Theme.Spacing.small) {
                Image(systemName: "heart.circle.fill")
                    .resizable()
                    .frame(width: 80, height: 80)
                    .foregroundColor(Theme.Colors.primaryPink)

                Text("Journey Together")
                    .font(Theme.Fonts.largeTitle)
                    .foregroundColor(Theme.Colors.textPrimary)

                Text("Your pregnancy companion")
                    .font(Theme.Fonts.subheadline)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            .padding(.bottom, Theme.Spacing.extraLarge)

            // Sign In Form
            VStack(spacing: Theme.Spacing.medium) {
                CustomTextField(placeholder: "Email", text: $email, keyboardType: .emailAddress)
                CustomTextField(placeholder: "Password", text: $password, isSecure: true)

                if let errorMessage = authViewModel.errorMessage {
                    Text(errorMessage)
                        .font(Theme.Fonts.caption)
                        .foregroundColor(Theme.Colors.error)
                }

                CustomButton(
                    title: "Sign In",
                    action: {
                        Task {
                            await authViewModel.signIn(email: email, password: password)
                        }
                    },
                    isLoading: authViewModel.isLoading
                )

                Button("Forgot Password?") {
                    Task {
                        await authViewModel.resetPassword(email: email)
                    }
                }
                .font(Theme.Fonts.callout)
                .foregroundColor(Theme.Colors.textSecondary)
            }
            .padding(Theme.Spacing.large)
            .background(Theme.Colors.cardBackground)
            .cornerRadius(Theme.CornerRadius.large)
            .shadow(color: Theme.Shadow.soft, radius: 8, x: 0, y: 4)
            .padding(.horizontal, Theme.Spacing.large)

            Spacer()

            // Sign Up Link
            HStack {
                Text("Don't have an account?")
                    .font(Theme.Fonts.callout)
                    .foregroundColor(Theme.Colors.textSecondary)

                Button("Sign Up") {
                    withAnimation {
                        isSignUp = true
                    }
                }
                .font(Theme.Fonts.callout)
                .foregroundColor(Theme.Colors.textPrimary)
                .fontWeight(.semibold)
            }
            .padding(.bottom, Theme.Spacing.large)
        }
    }
}

struct SignUpView: View {
    @EnvironmentObject var authViewModel: AuthenticationViewModel
    @Binding var isSignUp: Bool

    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.large) {
                // Header
                VStack(spacing: Theme.Spacing.small) {
                    Image(systemName: "heart.circle.fill")
                        .resizable()
                        .frame(width: 60, height: 60)
                        .foregroundColor(Theme.Colors.primaryPink)

                    Text("Create Account")
                        .font(Theme.Fonts.title1)
                        .foregroundColor(Theme.Colors.textPrimary)

                    Text("Start your journey with us")
                        .font(Theme.Fonts.subheadline)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                .padding(.top, Theme.Spacing.huge)

                // Sign Up Form
                VStack(spacing: Theme.Spacing.medium) {
                    CustomTextField(placeholder: "Name", text: $name)
                    CustomTextField(placeholder: "Email", text: $email, keyboardType: .emailAddress)
                    CustomTextField(placeholder: "Password", text: $password, isSecure: true)
                    CustomTextField(placeholder: "Confirm Password", text: $confirmPassword, isSecure: true)

                    if let errorMessage = authViewModel.errorMessage {
                        Text(errorMessage)
                            .font(Theme.Fonts.caption)
                            .foregroundColor(Theme.Colors.error)
                    }

                    if !password.isEmpty && password != confirmPassword {
                        Text("Passwords do not match")
                            .font(Theme.Fonts.caption)
                            .foregroundColor(Theme.Colors.error)
                    }

                    CustomButton(
                        title: "Sign Up",
                        action: {
                            Task {
                                await authViewModel.signUp(email: email, password: password, name: name)
                            }
                        },
                        isLoading: authViewModel.isLoading
                    )
                    .disabled(password != confirmPassword || password.isEmpty)
                }
                .padding(Theme.Spacing.large)
                .background(Theme.Colors.cardBackground)
                .cornerRadius(Theme.CornerRadius.large)
                .shadow(color: Theme.Shadow.soft, radius: 8, x: 0, y: 4)
                .padding(.horizontal, Theme.Spacing.large)

                // Sign In Link
                HStack {
                    Text("Already have an account?")
                        .font(Theme.Fonts.callout)
                        .foregroundColor(Theme.Colors.textSecondary)

                    Button("Sign In") {
                        withAnimation {
                            isSignUp = false
                        }
                    }
                    .font(Theme.Fonts.callout)
                    .foregroundColor(Theme.Colors.textPrimary)
                    .fontWeight(.semibold)
                }
                .padding(.bottom, Theme.Spacing.large)
            }
        }
        .background(
            LinearGradient(
                colors: [
                    Theme.Colors.primaryPink.opacity(0.3),
                    Theme.Colors.secondaryLavender.opacity(0.3),
                    Theme.Colors.accentPeach.opacity(0.3)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        )
    }
}
