import SwiftUI

struct ChatPanelView: View {
    @ObservedObject var viewModel: ChatViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Realtime command", systemImage: viewModel.isConnected ? "message.badge.filled.fill" : "message")
                    .font(.headline)
                Spacer()
                Button {
                    viewModel.isConnected ? viewModel.disconnect() : viewModel.connect()
                } label: {
                    Image(systemName: viewModel.isConnected ? "bolt.horizontal.circle.fill" : "bolt.horizontal.circle")
                }
                .accessibilityLabel(viewModel.isConnected ? "Ngắt chat" : "Kết nối chat")
            }

            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 8) {
                        ForEach(viewModel.messages) { message in
                            messageRow(message)
                                .id(message.id)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(minHeight: 150, maxHeight: 220)
                .onChange(of: viewModel.messages.count) { _, _ in
                    if let last = viewModel.messages.last {
                        withAnimation(.easeOut(duration: 0.2)) {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                }
            }

            HStack(spacing: 8) {
                TextField("Nhập chat hoặc lệnh: pet dậy", text: $viewModel.draft)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                Button {
                    viewModel.sendChat()
                } label: {
                    Image(systemName: "paperplane")
                }
                .buttonStyle(.bordered)
                .accessibilityLabel("Gửi chat")

                Button {
                    viewModel.sendPetCommand()
                } label: {
                    Image(systemName: "pawprint.fill")
                }
                .buttonStyle(.borderedProminent)
                .accessibilityLabel("Gửi lệnh pet")
            }

            Text(viewModel.statusMessage)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private func messageRow(_ message: ChatMessage) -> some View {
        VStack(alignment: message.isFromMobile ? .trailing : .leading, spacing: 3) {
            Text(title(for: message))
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(message.text ?? "")
                .font(.subheadline)
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(message.isFromMobile ? Color.teal.opacity(0.18) : Color(.tertiarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .frame(maxWidth: .infinity, alignment: message.isFromMobile ? .trailing : .leading)
    }

    private func title(for message: ChatMessage) -> String {
        let prefix = switch message.type {
        case .petCommand: "Command"
        case .commandResult: "Result"
        case .chatMessage: "Chat"
        case .messageAck: "Ack"
        case .typing: "Typing"
        case .error: "Error"
        }
        return "\(prefix) · \(message.deliveryState.rawValue)"
    }
}
