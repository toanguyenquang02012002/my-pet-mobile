import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var session: AuthSessionViewModel
    @StateObject private var viewModel = HomeViewModel()
    @State private var animateHeader = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                stats
                primaryAction
            }
            .padding(20)
        }
        .navigationTitle("Home")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
                        router.popToRoot()
                        session.signOut()
                    }
                } label: {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                }
                .accessibilityLabel("Đăng xuất")
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                animateHeader = true
            }
        }
    }

    private var header: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.teal.opacity(0.16))
                Text(session.user?.initials ?? "MP")
                    .font(.title3.bold())
                    .foregroundStyle(.teal)
            }
            .frame(width: 64, height: 64)
            .scaleEffect(animateHeader ? 1 : 0.82)

            VStack(alignment: .leading, spacing: 4) {
                Text("Xin chào, \(session.user?.displayName ?? "Pet Owner")")
                    .font(.title2.bold())
                Text(viewModel.petStatus)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .opacity(animateHeader ? 1 : 0)
        .offset(y: animateHeader ? 0 : 14)
    }

    private var stats: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 12)], spacing: 12) {
            ForEach(viewModel.quickStats) { stat in
                VStack(alignment: .leading, spacing: 8) {
                    Text(stat.title)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(stat.value)
                        .font(.headline)
                }
                .frame(maxWidth: .infinity, minHeight: 76, alignment: .leading)
                .padding(14)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
        }
    }

    private var primaryAction: some View {
        Button {
            router.navigate(to: .stream)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "video.fill")
                VStack(alignment: .leading, spacing: 2) {
                    Text("Mở live stream")
                        .font(.headline)
                    Text("Xem camera realtime từ Mac publisher")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.footnote.bold())
                    .foregroundStyle(.secondary)
            }
            .padding(16)
            .frame(maxWidth: .infinity)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        HomeView()
            .environmentObject(AppRouter())
            .environmentObject(AuthSessionViewModel())
    }
}
