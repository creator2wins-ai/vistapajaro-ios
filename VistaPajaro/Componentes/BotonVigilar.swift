import SwiftUI

struct BotonVigilar: View {
    let vigilando: Bool
    let accion: () -> Void
    var body: some View {
        Button(action: { withAnimation(Estilo.resorte) { accion() } }) {
            Label(vigilando ? "Parar vigilancia" : "Vigilar el jardín",
                  systemImage: vigilando ? "pause.fill" : "eye.fill")
                .font(.headline)
                .frame(maxWidth: .infinity).padding(.vertical, 16)
                .foregroundStyle(vigilando ? .white : .black)
                .background(vigilando ? AnyShapeStyle(.ultraThinMaterial) : AnyShapeStyle(Estilo.acento), in: Capsule())
                .overlay(BordeEspecular(forma: Capsule()))
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.impact(weight: .light), trigger: vigilando)
    }
}
