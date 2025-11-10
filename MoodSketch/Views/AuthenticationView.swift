import SwiftUI
import FirebaseAuth

struct AuthenticationView: View {
    @StateObject private var authService = FirebaseAuthService.shared
    @State private var isSignUp = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.purple.opacity(0.3), .blue.opacity(0.3)],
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
    @StateObject private var authService = FirebaseAuthService.shared
    @Binding var isSignUp: Bool

    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var showResetPassword = false

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            // Logo/Title
            VStack(spacing: 8) {
                Image(systemName: "paintpalette.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.purple)

                Text("MoodSketch")
                    .font(.system(size: 36, weight: .bold))

                Text("Transform emotions into art")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.bottom, 32)

            // Input fields
            VStack(spacing: 16) {
                TextField("Email", text: $email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(12)

                SecureField("Password", text: $password)
                    .textContentType(.password)
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(12)

                if let error = authService.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(.horizontal, 32)

            // Sign In Button
            Button {
                Task {
                    isLoading = true
                    try? await authService.signIn(email: email, password: password)
                    isLoading = false
                }
            } label: {
                HStack {
                    if isLoading {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Sign In")
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(.purple)
                .foregroundStyle(.white)
                .cornerRadius(12)
            }
            .disabled(email.isEmpty || password.isEmpty || isLoading)
            .padding(.horizontal, 32)

            // Forgot Password
            Button {
                showResetPassword = true
            } label: {
                Text("Forgot Password?")
                    .font(.subheadline)
                    .foregroundStyle(.purple)
            }

            Spacer()

            // Sign Up Link
            HStack {
                Text("Don't have an account?")
                    .foregroundStyle(.secondary)

                Button {
                    isSignUp = true
                } label: {
                    Text("Sign Up")
                        .fontWeight(.semibold)
                        .foregroundStyle(.purple)
                }
            }
            .padding(.bottom, 32)
        }
        .sheet(isPresented: $showResetPassword) {
            ResetPasswordView()
        }
    }
}

struct SignUpView: View {
    @StateObject private var authService = FirebaseAuthService.shared
    @Binding var isSignUp: Bool

    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var isLoading = false
    @State private var passwordMismatch = false

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            // Logo/Title
            VStack(spacing: 8) {
                Image(systemName: "paintpalette.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.purple)

                Text("Create Account")
                    .font(.system(size: 32, weight: .bold))

                Text("Join MoodSketch today")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.bottom, 32)

            // Input fields
            VStack(spacing: 16) {
                TextField("Email", text: $email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(12)

                SecureField("Password", text: $password)
                    .textContentType(.newPassword)
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(12)

                SecureField("Confirm Password", text: $confirmPassword)
                    .textContentType(.newPassword)
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(12)

                if passwordMismatch {
                    Text("Passwords do not match")
                        .font(.caption)
                        .foregroundStyle(.red)
                }

                if let error = authService.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(.horizontal, 32)

            // Sign Up Button
            Button {
                if password != confirmPassword {
                    passwordMismatch = true
                    return
                }

                passwordMismatch = false
                Task {
                    isLoading = true
                    try? await authService.signUp(email: email, password: password)
                    isLoading = false
                }
            } label: {
                HStack {
                    if isLoading {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Sign Up")
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(.purple)
                .foregroundStyle(.white)
                .cornerRadius(12)
            }
            .disabled(email.isEmpty || password.isEmpty || confirmPassword.isEmpty || isLoading)
            .padding(.horizontal, 32)

            Spacer()

            // Sign In Link
            HStack {
                Text("Already have an account?")
                    .foregroundStyle(.secondary)

                Button {
                    isSignUp = false
                } label: {
                    Text("Sign In")
                        .fontWeight(.semibold)
                        .foregroundStyle(.purple)
                }
            }
            .padding(.bottom, 32)
        }
    }
}

struct ResetPasswordView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var authService = FirebaseAuthService.shared

    @State private var email = ""
    @State private var isLoading = false
    @State private var showSuccess = false

    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                Text("Reset Password")
                    .font(.title.bold())
                    .padding(.top, 32)

                Text("Enter your email address and we'll send you a link to reset your password.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                TextField("Email", text: $email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
                    .padding(.horizontal, 32)

                if let error = authService.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                }

                if showSuccess {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        Text("Password reset email sent!")
                            .font(.subheadline)
                            .foregroundStyle(.green)
                    }
                }

                Button {
                    Task {
                        isLoading = true
                        try? await authService.resetPassword(email: email)
                        isLoading = false
                        showSuccess = true

                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            dismiss()
                        }
                    }
                } label: {
                    HStack {
                        if isLoading {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text("Send Reset Link")
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.purple)
                    .foregroundStyle(.white)
                    .cornerRadius(12)
                }
                .disabled(email.isEmpty || isLoading)
                .padding(.horizontal, 32)

                Spacer()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct ProfileView: View {
    @StateObject private var authService = FirebaseAuthService.shared
    @State private var showDeleteConfirmation = false

    var body: some View {
        NavigationView {
            List {
                Section {
                    HStack {
                        Text("Email")
                        Spacer()
                        Text(authService.user?.email ?? "Unknown")
                            .foregroundStyle(.secondary)
                    }

                    HStack {
                        Text("User ID")
                        Spacer()
                        Text(authService.userId ?? "Unknown")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Section {
                    Button(role: .destructive) {
                        try? authService.signOut()
                    } label: {
                        HStack {
                            Spacer()
                            Text("Sign Out")
                            Spacer()
                        }
                    }
                }

                Section {
                    Button(role: .destructive) {
                        showDeleteConfirmation = true
                    } label: {
                        HStack {
                            Spacer()
                            Text("Delete Account")
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Profile")
            .alert("Delete Account", isPresented: $showDeleteConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    Task {
                        try? await authService.deleteAccount()
                    }
                }
            } message: {
                Text("Are you sure you want to delete your account? This action cannot be undone.")
            }
        }
    }
}

#Preview {
    AuthenticationView()
}
