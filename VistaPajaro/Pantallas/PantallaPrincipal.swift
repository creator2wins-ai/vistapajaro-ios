import SwiftUI

struct PantallaPrincipal: View {
    @EnvironmentObject var vigilante: Vigilante
    @AppStorage("rtspURL") private var rtspURL = ""
    @State private var editando = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if rtspURL.isEmpty {
                        ContentUnavailableView("Añade tu cámara", systemImage: "video.badge.plus",
                            description: Text("Pega la dirección RTSP de la cámara del jardín."))
                            .padding(.vertical, 40).tarjetaCristal()
                    } else {
                        TarjetaCamara(url: rtspURL, reproductor: vigilante.reproductor,
                                      estado: vigilante.estado, vigilando: vigilante.vigilando)
                    }
                    BotonVigilar(vigilando: vigilante.vigilando) {
                        vigilante.vigilando ? vigilante.parar() : vigilante.empezar()
                    }
                    .disabled(rtspURL.isEmpty)

                    if !vigilante.avistamientos.isEmpty {
                        HStack {
                            Text("Hoy en el jardín").font(.title3.bold())
                            Spacer()
                            Text("\(vigilante.avistamientos.count)").monospacedDigit().foregroundStyle(.secondary)
                        }
                        .padding(.top, 8)
                        ForEach(vigilante.avistamientos) { FilaAvistamiento(avistamiento: $0) }
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }
                }
                .padding()
                .animation(Estilo.resorte, value: vigilante.avistamientos)
            }
            .background(Estilo.fondo.ignoresSafeArea())
            .navigationTitle("VistaPájaro")
            .toolbar {
                Button { editando = true } label: { Image(systemName: "video.fill") }
            }
            .sheet(isPresented: $editando) { AjustesCamara(rtspURL: $rtspURL) }
        }
        .preferredColorScheme(.dark)
    }
}
