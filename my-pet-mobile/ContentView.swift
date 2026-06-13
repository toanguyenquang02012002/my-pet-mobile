//
//  ContentView.swift
//  my-pet-mobile
//
//  Created by Nguyễn Toán on 11/6/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var session = AuthSessionViewModel()
    @StateObject private var router = AppRouter()

    var body: some View {
        ZStack {
            if session.isAuthenticated {
                NavigationStack(path: $router.path) {
                    HomeView()
                        .navigationDestination(for: AppRoute.self) { route in
                            switch route {
                            case .stream:
                                StreamViewerView()
                            }
                        }
                }
                .environmentObject(router)
                .environmentObject(session)
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))
            } else {
                SignInView()
                    .environmentObject(session)
                    .transition(.asymmetric(
                        insertion: .move(edge: .leading).combined(with: .opacity),
                        removal: .move(edge: .trailing).combined(with: .opacity)
                    ))
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.86), value: session.isAuthenticated)
    }
}

#Preview {
    ContentView()
}
