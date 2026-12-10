import CoreGraphics

/// Compara fotogramas reducidos a 64x36 en gris. Barato y suficiente para un comedero.
final class DetectorMovimiento {
    private var anterior: [UInt8]?
    private let ancho = 64, alto = 36
    var umbralPixel = 25          // cambio de brillo que cuenta como "distinto"
    var fraccionMinima = 0.004    // ~9 píxeles de 2304: un pájaro pequeño

    func hayMovimiento(_ img: CGImage) -> Bool {
        var px = [UInt8](repeating: 0, count: ancho * alto)
        guard let ctx = CGContext(data: &px, width: ancho, height: alto, bitsPerComponent: 8,
                                  bytesPerRow: ancho, space: CGColorSpaceCreateDeviceGray(),
                                  bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
        ctx.interpolationQuality = .low
        ctx.draw(img, in: CGRect(x: 0, y: 0, width: ancho, height: alto))
        defer { anterior = px }
        guard let prev = anterior else { return false }
        let distintos = zip(px, prev).filter { abs(Int($0) - Int($1)) > umbralPixel }.count
        return Double(distintos) / Double(px.count) >= fraccionMinima
    }
}
