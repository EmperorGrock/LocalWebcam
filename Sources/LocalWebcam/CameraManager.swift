import Foundation
import AVFoundation
import SwiftUI

/// Manages the AVCaptureSession, device discovery, selection, and mirror state.
@MainActor
final class CameraManager: ObservableObject {
    private enum PreferenceKey {
        static let selectedDeviceID = "LocalWebcam.selectedDeviceID"
        static let reflectHorizontally = "LocalWebcam.reflectHorizontally"
        static let reflectVertically = "LocalWebcam.reflectVertically"
    }

    /// Discovered video devices (built-in + external).
    @Published var availableDevices: [AVCaptureDevice] = []

    /// The uniqueID of the currently selected camera. Nil means no camera.
    @Published var selectedDeviceID: String? = UserDefaults.standard.string(
        forKey: PreferenceKey.selectedDeviceID
    ) {
        didSet {
            guard oldValue != selectedDeviceID else { return }
            if let selectedDeviceID {
                UserDefaults.standard.set(selectedDeviceID, forKey: PreferenceKey.selectedDeviceID)
            } else {
                UserDefaults.standard.removeObject(forKey: PreferenceKey.selectedDeviceID)
            }
            reconfigureSession()
        }
    }

    /// Mirror the preview horizontally.
    @Published var reflectHorizontally: Bool = UserDefaults.standard.bool(
        forKey: PreferenceKey.reflectHorizontally
    ) {
        didSet {
            UserDefaults.standard.set(reflectHorizontally, forKey: PreferenceKey.reflectHorizontally)
        }
    }

    /// Mirror the preview vertically.
    @Published var reflectVertically: Bool = UserDefaults.standard.bool(
        forKey: PreferenceKey.reflectVertically
    ) {
        didSet {
            UserDefaults.standard.set(reflectVertically, forKey: PreferenceKey.reflectVertically)
        }
    }

    /// The capture session. Non-isolated so it can be bound to the preview layer
    /// and driven from the serial session queue.
    nonisolated let session = AVCaptureSession()

    // Accessed only from _reconfigureSession on sessionQueue.
    nonisolated(unsafe) private var currentInput: AVCaptureDeviceInput?
    nonisolated private let sessionQueue = DispatchQueue(label: "localwebcam.session.queue")

    init() {
        refreshDevices()
    }

    /// Re-scan for cameras (useful after plugging/unplugging or granting permission).
    func refreshDevices() {
        let discovery = AVCaptureDevice.DiscoverySession(
            deviceTypes: [
                .builtInWideAngleCamera,
                .external,
            ],
            mediaType: .video,
            position: .unspecified
        )
        availableDevices = discovery.devices
        if let selectedDeviceID,
           !availableDevices.contains(where: { $0.uniqueID == selectedDeviceID }),
           let firstDevice = availableDevices.first {
            self.selectedDeviceID = firstDevice.uniqueID
        }
    }

    /// Call once the preview layer exists so the session is bound and a camera is selected.
    func bindPreviewLayer(_ layer: AVCaptureVideoPreviewLayer) {
        layer.session = session
        if selectedDeviceID == nil {
            selectedDeviceID = availableDevices.first?.uniqueID
        } else {
            reconfigureSession()
        }
    }

    private func reconfigureSession() {
        guard let deviceID = selectedDeviceID else { return }
        sessionQueue.async { [weak self] in
            self?._reconfigureSession(deviceID: deviceID)
        }
    }

    /// Runs on the session queue. Swaps the capture input and (re)starts the session.
    nonisolated private func _reconfigureSession(deviceID: String) {
        let discovery = AVCaptureDevice.DiscoverySession(
            deviceTypes: [
                .builtInWideAngleCamera,
                .external,
            ],
            mediaType: .video,
            position: .unspecified
        )
        let device = discovery.devices.first { $0.uniqueID == deviceID }

        session.beginConfiguration()
        if let input = currentInput {
            session.removeInput(input)
            currentInput = nil
        }
        if let device = device {
            do {
                let input = try AVCaptureDeviceInput(device: device)
                if session.canAddInput(input) {
                    session.addInput(input)
                    currentInput = input
                }
            } catch {
                print("LocalWebcam: failed to create device input: \(error)")
            }
        }
        session.commitConfiguration()
        if !session.isRunning {
            session.startRunning()
        }
    }

    func stop() {
        sessionQueue.async {
            self.session.stopRunning()
        }
    }
}
