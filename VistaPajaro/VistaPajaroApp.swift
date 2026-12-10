import SwiftUI

@main
struct VistaPajaroApp: App {
    @StateObject private var vigilante = Vigilante()
    init() { Avisos.pedirPermiso() }
    var body: some Scene {
        WindowGroup { PantallaPrincipal().environmentObject(vigilante) }
    }
}
