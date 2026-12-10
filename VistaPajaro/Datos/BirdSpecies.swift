import UIKit

/// Un avistamiento detectado por la cámara del jardín.
struct Avistamiento: Identifiable, Hashable {
    let id: UUID
    let especie: String
    let nombreCientifico: String?
    let confianza: Float
    let recorte: UIImage
    let fecha: Date

    init(id: UUID = UUID(), especie: String, nombreCientifico: String? = nil,
         confianza: Float, recorte: UIImage, fecha: Date = .now) {
        self.id = id; self.especie = especie; self.nombreCientifico = nombreCientifico
        self.confianza = confianza; self.recorte = recorte; self.fecha = fecha
    }
}

/// Datos de ejemplo, solo para vistas previas. Nunca se usan en la app real.
enum BirdSpeciesMock {
    static let avistamientos: [Avistamiento] = [
        .init(especie: "Petirrojo europeo", nombreCientifico: "Erithacus rubecula", confianza: 0.94,
              recorte: UIImage(systemName: "bird.fill")!, fecha: .now.addingTimeInterval(-300)),
        .init(especie: "Carbonero común", nombreCientifico: "Parus major", confianza: 0.88,
              recorte: UIImage(systemName: "bird.fill")!, fecha: .now.addingTimeInterval(-2400)),
        .init(especie: "Jilguero europeo", nombreCientifico: "Carduelis carduelis", confianza: 0.81,
              recorte: UIImage(systemName: "bird.fill")!, fecha: .now.addingTimeInterval(-7200)),
    ]
}
