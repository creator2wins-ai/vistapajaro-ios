import SwiftUI
import MobileVLCKit

struct TarjetaCamara: View {
    let url: String
    let reproductor: VLCMediaPlayer
    let estado: String
    let vigilando: Bool
    var body: some View {
        CamaraView(url: url, reproductor: reproductor)
            .aspectRatio(16/9, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: Estilo.radioTarjeta, style: .continuous))
            .overlay(BordeEspecular(forma: RoundedRectangle(cornerRadius: Estilo.radioTarjeta, style: .continuous)))
            .overlay(alignment: .topLeading) { PildoraEstado(texto: estado, activo: vigilando).padding(12) }
            .shadow(color: .black.opacity(0.5), radius: 30, y: 16)
    }
}
