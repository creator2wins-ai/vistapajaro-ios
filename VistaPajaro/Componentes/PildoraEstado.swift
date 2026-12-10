import SwiftUI

struct PildoraEstado: View {
    let texto: String
    let activo: Bool
    var body: some View {
        HStack(spacing: 6) {
            Circle().fill(activo ? Estilo.acento : .white.opacity(0.4)).frame(width: 7, height: 7)
            Text(texto).font(.caption.weight(.semibold)).monospacedDigit()
        }
        .padding(.horizontal, 12).padding(.vertical, 7)
        .pildoraCristal()
        .animation(Estilo.resorte, value: texto)
    }
}
