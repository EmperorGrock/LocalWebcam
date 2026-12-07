import SwiftUI

@main
struct LocalWebcamApp: App {
    @StateObject private var cameraManager = CameraManager()

    var body: some Scene {
        WindowGroup("Local Webcam") {
            ContentView()
                .environmentObject(cameraManager)
        }
        .defaultSize(width: 960, height: 640)
        .commands {
            CommandMenu("Camera") {
                Button("Refresh Cameras") {
                    cameraManager.refreshDevices()
                }
                .keyboardShortcut("r", modifiers: [.command])

                Divider()

                ForEach(cameraManager.availableDevices, id: \.uniqueID) { device in
                    let isSelected = cameraManager.selectedDeviceID == device.uniqueID
                    Button("\(isSelected ? "✓ " : "")\(device.localizedName)") {
                        cameraManager.selectedDeviceID = device.uniqueID
                    }
                }

                if cameraManager.availableDevices.isEmpty {
                    Text("No cameras found")
                        .foregroundStyle(.secondary)
                }

                Divider()

                Toggle("Reflect Horizontally", isOn: $cameraManager.reflectHorizontally)
                Toggle("Reflect Vertically", isOn: $cameraManager.reflectVertically)
            }
        }
    }
}
