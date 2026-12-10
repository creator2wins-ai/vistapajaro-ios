import SwiftUI
import MobileVLCKit
import Vision

/// Cada segundo saca un fotograma, mira si hay movimiento, busca un pájaro, lo recorta e identifica.
@MainActor
final class Vigilante: ObservableObject {
    let reproductor = VLCMediaPlayer()
    @Published var vigilando = false
    @Published var estado = "En pausa"
    @Published var avistamientos: [Avistamiento] = []

    private var temporizador: Timer?
    private let movimiento = DetectorMovimiento()
    private let identificador = Identificador()
    private var ultimoAviso: [String: Date] = [:]
    private let enfriamiento: TimeInterval = 10 * 60
    private let fotoTemporal = FileManager.default.temporaryDirectory.appendingPathComponent("fotograma.jpg")

    func empezar() {
        vigilando = true; estado = "Vigilando"
        UIApplication.shared.isIdleTimerDisabled = true      // que no se bloquee la pantalla
        temporizador = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.capturar() }
        }
    }
    func parar() {
        vigilando = false; estado = "En pausa"
        temporizador?.invalidate(); temporizador = nil
        UIApplication.shared.isIdleTimerDisabled = false
    }

    private func capturar() {
        guard reproductor.isPlaying else { estado = "Conectando con la cámara…"; return }
        try? FileManager.default.removeItem(at: fotoTemporal)
        reproductor.saveVideoSnapshot(at: fotoTemporal.path, withWidth: 0, andHeight: 0)
        // VLC escribe la foto de forma asíncrona: la leemos un poco después
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in self?.analizar() }
    }

    private func analizar() {
        guard let img = UIImage(contentsOfFile: fotoTemporal.path)?.cgImage else { return }
        guard movimiento.hayMovimiento(img) else { estado = "Vigilando"; return }
        estado = "Movimiento…"
        Task.detached(priority: .userInitiated) { [identificador] in
            let r = identificador.analizar(img)
            await MainActor.run { self.resultado(r) }
        }
    }

    private func resultado(_ r: Identificacion?) {
        guard let r else { estado = "Vigilando"; return }
        estado = "\(r.especie) (\(Int(r.confianza * 100))%)"
        if let t = ultimoAviso[r.especie], Date().timeIntervalSince(t) < enfriamiento { return }
        ultimoAviso[r.especie] = Date()
        let foto = UIImage(cgImage: r.recorte)
        avistamientos.insert(Avistamiento(especie: r.especie, confianza: r.confianza, recorte: foto), at: 0)
        Avisos.enviar(especie: r.especie, confianza: r.confianza, foto: foto)
    }
}
