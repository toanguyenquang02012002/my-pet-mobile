import SwiftUI

struct StreamViewerView: View {
    @StateObject private var viewModel = StreamViewerViewModel()
    @StateObject private var chatViewModel = ChatViewModel()

    var body: some View {
        VStack(spacing: 0) {
            streamCanvas
            ScrollView {
                controls
            }
        }
        .background(Color(.systemBackground))
        .navigationTitle("My Pet Stream")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            chatViewModel.configure(serverURL: viewModel.serverURL, roomId: viewModel.roomId)
        }
    }

    private var streamCanvas: some View {
        ZStack {
            Color.black

            if let image = viewModel.currentImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "display.and.arrow.down")
                        .font(.system(size: 44, weight: .medium))
                    Text(viewModel.state.title)
                        .font(.headline)
                    Text("Chưa có frame từ Mac publisher.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .foregroundStyle(.white)
                .transition(.opacity)
            }
        }
        .aspectRatio(16 / 9, contentMode: .fit)
        .frame(maxWidth: .infinity)
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Server")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextField("http://<ip-mac>:8080", text: $viewModel.serverURL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .keyboardType(.URL)
                    .textFieldStyle(.roundedBorder)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Room")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextField("dev", text: $viewModel.roomId)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .textFieldStyle(.roundedBorder)
                    
            }

            HStack(spacing: 12) {
                Button {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                        if viewModel.isConnected {
                            viewModel.disconnect()
                            chatViewModel.disconnect()
                        } else {
                            chatViewModel.configure(serverURL: viewModel.serverURL, roomId: viewModel.roomId)
                            viewModel.connect()
                            chatViewModel.connect()
                        }
                    }
                } label: {
                    Label(viewModel.isConnected ? "Disconnect" : "Connect", systemImage: viewModel.isConnected ? "stop.fill" : "play.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }

            HStack {
                Label(viewModel.state.title, systemImage: viewModel.isConnected ? "dot.radiowaves.left.and.right" : "circle")
                Spacer()
                Text("\(viewModel.receivedFrames) frames")
            }
            .font(.footnote)
            .foregroundStyle(.secondary)

            HStack {
                Text("Render \(viewModel.renderFPS) FPS")
                Spacer()
                Text("shown \(viewModel.displayedFrames) / dropped \(viewModel.droppedFrames)")
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            Text(viewModel.statusMessage)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .lineLimit(3)

            ChatPanelView(viewModel: chatViewModel)
                
        }
        .padding(16)
    }
}

#Preview {
    StreamViewerView()
}
