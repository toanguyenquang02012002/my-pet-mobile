import SwiftUI

struct SignInView: View {
    @EnvironmentObject private var session: AuthSessionViewModel
    @State private var email = ""
    @State private var password = ""
    @State private var showForm = false

    var body: some View {
        VStack(spacing: 28) {
            Spacer(minLength: 24)

            VStack(spacing: 14) {
                Image(systemName: "pawprint.circle.fill")
                    .font(.system(size: 72))
                    .foregroundStyle(.teal)
                    .symbolEffect(.pulse, options: .repeating, value: showForm)

                VStack(spacing: 6) {
                    Text("My Pet")
                        .font(.largeTitle.bold())
                    Text("Đăng nhập để xem camera và trạng thái thú cưng.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .offset(y: showForm ? 0 : 18)
            .opacity(showForm ? 1 : 0)

            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Email")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    TextField("owner@example.com", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .textFieldStyle(.roundedBorder)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Password")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    SecureField("Ít nhất 6 ký tự", text: $password)
                        .textContentType(.password)
                        .textFieldStyle(.roundedBorder)
                }

                if let errorMessage = session.errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }

                Button {
                    Task {
                        await session.signIn(email: email, password: password)
                    }
                } label: {
                    HStack {
                        if session.isAuthenticating {
                            ProgressView()
                                .tint(.white)
                        }
                        Text(session.isAuthenticating ? "Đang đăng nhập" : "Đăng nhập")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(session.isAuthenticating)
            }
            .padding(20)
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .shadow(color: .black.opacity(0.08), radius: 20, y: 10)
            .offset(y: showForm ? 0 : 24)
            .opacity(showForm ? 1 : 0)

            Spacer(minLength: 24)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            LinearGradient(
                colors: [Color(.systemBackground), Color.teal.opacity(0.16), Color(.secondarySystemBackground)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        }
        .animation(.spring(response: 0.38, dampingFraction: 0.86), value: session.errorMessage)
        .onAppear {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.82)) {
                showForm = true
            }
        }
    }
}

#Preview {
    SignInView()
        .environmentObject(AuthSessionViewModel())
}
