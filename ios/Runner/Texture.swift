import AVFoundation
import Flutter

class Texture: NSObject, FlutterTexture {
    private let player: AVPlayer
    private let videoOutput: AVPlayerItemVideoOutput

    init(player: AVPlayer) {
        self.player = player

        let pixelBufferAttributes: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
        ]
        self.videoOutput = AVPlayerItemVideoOutput(pixelBufferAttributes: pixelBufferAttributes)

        super.init()

        // Attach the video output to the player's current item
        if let currentItem = player.currentItem {
            currentItem.add(videoOutput)
        }
    }

    func copyPixelBuffer() -> Unmanaged<CVPixelBuffer>? {
        // Ensure the video output has the latest pixel buffer for the current time
        let currentTime = player.currentTime()

        guard let pixelBuffer = videoOutput.copyPixelBuffer(forItemTime: currentTime, itemTimeForDisplay: nil) else {
            return nil
        }

        // Use Unmanaged.passRetained to convert CVPixelBuffer to Unmanaged<CVPixelBuffer>
        return Unmanaged.passRetained(pixelBuffer)
    }

    func onTextureUnregistered() {
        // Clean up resources if needed
    }
}
