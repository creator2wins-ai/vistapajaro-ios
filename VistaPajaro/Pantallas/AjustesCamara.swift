import SwiftUI

struct AjustesCamara: View {
    @Binding var rtspURL: String
    @Environment(\.dismiss) private var cerrar
    var body: some View {
        NavigationStack {
            Form {
                Section(footer: Text("Tapo: rtsp://usuario:clave@IP:554/stream2. La cuenta de cámara se crea en la app Tapo › Ajustes › Avanzado.")) {
                    TextField("rtsp://…", text: $rtspURL)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                        .font(.body.monospaced())
                }
            }
            .scrollContentBackground(.hidden)
            .background(Estilo.fondo)
            .navigationTitle("Cámara del jardín")
            .toolbar { Button("Listo") { cerrar() } }
        }
        .preferredColorScheme(.dark)
    }
}
