import Combine
import SwiftUI
import UIKit

@MainActor
final class StreamViewerViewModel: ObservableObject {
    @Published var serverURL: String
    @Published var roomId: String
    @Published var state: StreamConnectionState = .idle
    @Published var statusMessage = "Nhập server URL rồi bấm Connect để xem live."
    @Published var currentImage: UIImage?
    @Published var receivedFrames = 0
    @Published var displayedFrames = 0
    @Published var droppedFrames = 0
    @Published var receivedBytes = 0
    @Published var renderFPS = 120

    private let service: StreamSubscriberService
    private let decodeQueue = DispatchQueue(label: "com.mypet.stream.frame-decode", qos: .userInteractive)
    private var frameBuffer: [UIImage] = []
    private var renderTask: Task<Void, Never>?
    private let minRenderFPS = 60
    private let maxRenderFPS = 120
    private let maxBufferedFrames = 8

    init() {
        let environment = StreamEnvironment.current
        self.service = StreamSubscriberService()
        self.serverURL = environment.serverBaseURL.absoluteString
        self.roomId = environment.roomId
        bindService()
    }

    deinit {
        renderTask?.cancel()
    }

    var isConnected: Bool {
        if case .connected = state {
            return true
        }
        return false
    }

    func connect() {
        guard let baseURL = URL(string: serverURL.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            state = .failed("Server URL không hợp lệ.")
            statusMessage = "Server URL không hợp lệ."
            return
        }

        StreamEnvironment.save(serverURL: baseURL.absoluteString, roomId: cleanRoomId)
        let environment = StreamEnvironment(
            name: .dev,
            serverBaseURL: baseURL,
            roomId: cleanRoomId,
            clientId: "iphone"
        )

        let url = environment.subscriberWebSocketURL
        frameBuffer.removeAll(keepingCapacity: true)
        currentImage = nil
        receivedFrames = 0
        displayedFrames = 0
        droppedFrames = 0
        receivedBytes = 0
        renderFPS = maxRenderFPS
        state = .connecting(url)
        statusMessage = "Đang kết nối BE..."
        startRenderLoop()
        service.connect(to: url)
    }

    func disconnect() {
        service.disconnect()
        stopRenderLoop()
        frameBuffer.removeAll(keepingCapacity: false)
        state = .disconnected
        statusMessage = "Đã ngắt kết nối."
    }

    private var cleanRoomId: String {
        let value = roomId.trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? "dev" : value
    }

    private func bindService() {
        service.onStatus = { [weak self] message in
            Task { @MainActor in
                guard let self else { return }
                self.statusMessage = message
                if case .connecting(let url) = self.state {
                    self.state = .connected(url)
                }
            }
        }

        service.onFrame = { [weak self] data in
            self?.decodeQueue.async { [weak self] in
                guard let image = UIImage(data: data) else { return }
                Task { @MainActor in
                    self?.enqueueFrame(image, byteCount: data.count)
                }
            }
        }

        service.onDisconnect = { [weak self] reason in
            Task { @MainActor in
                guard let self else { return }
                let message = reason ?? "Không rõ lý do"
                self.stopRenderLoop()
                self.frameBuffer.removeAll(keepingCapacity: false)
                self.state = .failed(message)
                self.statusMessage = "Mất kết nối: \(message)"
            }
        }
        
        service.onPeerTyping = { [weak self] isTyping in
        }
    }

    private func enqueueFrame(_ image: UIImage, byteCount: Int) {
        if frameBuffer.count >= maxBufferedFrames {
            frameBuffer.removeFirst()
            droppedFrames += 1
        }

        frameBuffer.append(image)
        receivedFrames += 1
        receivedBytes += byteCount

        if case .connecting(let url) = state {
            state = .connected(url)
        }
        statusMessage = "Đang nhận live."
    }

    private func startRenderLoop() {
        stopRenderLoop()

        renderTask = Task { [weak self] in
            while !Task.isCancelled {
                guard let self else { return }
                let fps = await MainActor.run {
                    min(max(self.renderFPS, self.minRenderFPS), self.maxRenderFPS)
                }
                let interval = UInt64(1_000_000_000 / fps)

                try? await Task.sleep(nanoseconds: interval)
                await MainActor.run {
                    self.displayNextFrame()
                }
            }
        }
    }

    private func stopRenderLoop() {
        renderTask?.cancel()
        renderTask = nil
    }

    private func displayNextFrame() {
        guard !frameBuffer.isEmpty else { return }
        currentImage = frameBuffer.removeFirst()
        displayedFrames += 1
    }
}
