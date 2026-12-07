import SwiftUI
import AVFoundation

/// NSView-backed SwiftUI view that hosts an AVCaptureVideoPreviewLayer.
struct CameraPreviewView: NSViewRepresentable {
    @EnvironmentObject private var cameraManager: CameraManager

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        view.wantsLayer = true

        let layer = AVCaptureVideoPreviewLayer()
        layer.videoGravity = .resizeAspectFill
        view.layer = layer

        cameraManager.bindPreviewLayer(layer)

        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
    }
}
