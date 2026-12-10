import SwiftUI
import MobileVLCKit

/// Muestra el vídeo RTSP con VLC. El mismo reproductor lo usa el Vigilante para sacar fotogramas.
struct CamaraView: UIViewRepresentable {
    let url: String
    let reproductor: VLCMediaPlayer

    func makeUIView(context: Context) -> UIView {
        let vista = UIView(); vista.backgroundColor = .black
        reproductor.drawable = vista
        abrir()
        return vista
    }
    func updateUIView(_ vista: UIView, context: Context) {
        if reproductor.media?.url?.absoluteString != url { abrir() }
    }
    private func abrir() {
        guard let u = URL(string: url) else { return }
        let media = VLCMedia(url: u)
        media.addOptions(["network-caching": 300, "rtsp-tcp": true])
        reproductor.media = media
        reproductor.play()
    }
}
