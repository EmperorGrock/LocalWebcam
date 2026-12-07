import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var cameraManager: CameraManager

    var body: some View {
        Group {
            if cameraManager.availableDevices.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "video.slash.circle.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(.secondary)
                    Text("No camera available")
                        .font(.headline)
                    Text("Connect a camera and grant camera permission, then choose “Refresh Cameras.”")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                CameraPreviewView()
                    .scaleEffect(
                        x: cameraManager.reflectHorizontally ? -1 : 1,
                        y: cameraManager.reflectVertically ? -1 : 1
                    )
            }
        }
        .background {
            WindowFrameRestorationView()
                    .frame(width: 0, height: 0)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
        }
    }
}

private struct WindowFrameRestorationView: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        WindowFrameRestorationNSView()
    }

    func updateNSView(_ nsView: NSView, context: Context) {}
}

private final class WindowFrameRestorationNSView: NSView {
    private weak var configuredWindow: NSWindow?

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        guard let window, configuredWindow !== window else { return }
        configuredWindow = window

        let autosaveName = "LocalWebcamMainWindow"
        window.setFrameUsingName(autosaveName)
        window.setFrameAutosaveName(autosaveName)
    }
}
