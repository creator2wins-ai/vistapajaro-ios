import SwiftUI

/// Tokens de diseño Avifauna (Apple Liquid Glass, modo oscuro de campo).
enum Estilo {
    static let fondo = Color(red: 0x07/255, green: 0x09/255, blue: 0x0B/255)   // #07090B
    static let acento = Color(red: 0x34/255, green: 0xD3/255, blue: 0x99/255)  // #34D399 verde mockup
    static let alerta = Color(red: 0xF4/255, green: 0x3F/255, blue: 0x5E/255)  // #F43F5E
    static let aviso  = Color(red: 0xF5/255, green: 0x9E/255, blue: 0x0B/255)  // #F59E0B
    static let radioTarjeta: CGFloat = 30
    static let radioBoton: CGFloat = 16
    static let resorte = Animation.spring(response: 0.45, dampingFraction: 0.86)
}

/// Borde especular de 1px: blanco 22% → 4%.
struct BordeEspecular<S: InsettableShape>: View {
    let forma: S
    var body: some View {
        forma.strokeBorder(LinearGradient(colors: [.white.opacity(0.22), .white.opacity(0.04)],
                                          startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
    }
}

struct Cristal<S: InsettableShape>: ViewModifier {
    let forma: S
    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial, in: forma)
            .overlay(BordeEspecular(forma: forma))
            .shadow(color: .black.opacity(0.45), radius: 24, y: 12)
    }
}

extension View {
    func tarjetaCristal() -> some View {
        modifier(Cristal(forma: RoundedRectangle(cornerRadius: Estilo.radioTarjeta, style: .continuous)))
    }
    func pildoraCristal() -> some View { modifier(Cristal(forma: Capsule())) }
    func botonCristal() -> some View {
        modifier(Cristal(forma: RoundedRectangle(cornerRadius: Estilo.radioBoton, style: .continuous)))
    }
}
