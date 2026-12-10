import Vision
import CoreML

struct Identificacion { let especie: String; let confianza: Float; let recorte: CGImage }

/// 1) Apple Vision confirma que hay un pájaro. 2) Recorta la zona que llama la atención.
/// 3) El modelo de especies (Aves.mlmodelc, opcional) dice cuál es.
final class Identificador: @unchecked Sendable {
    private let modeloEspecies: VNCoreMLModel? = {
        guard let url = Bundle.main.url(forResource: "Aves", withExtension: "mlmodelc"),
              let ml = try? MLModel(contentsOf: url) else { return nil }
        return try? VNCoreMLModel(for: ml)
    }()
    private let nombres: [String: String] = {
        guard let url = Bundle.main.url(forResource: "nombres_es", withExtension: "json"),
              let d = try? Data(contentsOf: url),
              let j = try? JSONDecoder().decode([String: String].self, from: d) else { return [:] }
        return j
    }()
    var minimoPajaro: Float = 0.3
    var minimoEspecie: Float = 0.5

    func analizar(_ img: CGImage) -> Identificacion? {
        guard let recorte = recortarPajaro(img) else { return nil }
        guard let modeloEspecies else {
            return Identificacion(especie: "Pájaro", confianza: 1, recorte: recorte)
        }
        let req = VNCoreMLRequest(model: modeloEspecies)
        req.imageCropAndScaleOption = .centerCrop
        try? VNImageRequestHandler(cgImage: recorte).perform([req])
        guard let top = (req.results as? [VNClassificationObservation])?.first,
              top.confidence >= minimoEspecie else {
            return Identificacion(especie: "Pájaro sin identificar", confianza: 0, recorte: recorte)
        }
        let nombre = nombres[top.identifier.uppercased()] ?? top.identifier.capitalized
        return Identificacion(especie: nombre, confianza: top.confidence, recorte: recorte)
    }

    private func recortarPajaro(_ img: CGImage) -> CGImage? {
        let saliencia = VNGenerateObjectnessBasedSaliencyImageRequest()
        try? VNImageRequestHandler(cgImage: img).perform([saliencia])
        let W = CGFloat(img.width), H = CGFloat(img.height)
        let cajas = (saliencia.results?.first?.salientObjects ?? []).map { o -> CGRect in
            let b = o.boundingBox   // normalizada, origen abajo-izquierda
            return CGRect(x: b.minX * W, y: (1 - b.maxY) * H, width: b.width * W, height: b.height * H)
        }
        for caja in cajas.sorted(by: { $0.width * $0.height < $1.width * $1.height }) {
            let lado = max(caja.width, caja.height) * 1.4          // margen y cuadrado
            let r = CGRect(x: caja.midX - lado / 2, y: caja.midY - lado / 2, width: lado, height: lado)
                .intersection(CGRect(x: 0, y: 0, width: W, height: H))
            guard let c = img.cropping(to: r), esPajaro(c) else { continue }
            return c
        }
        return nil
    }

    private func esPajaro(_ img: CGImage) -> Bool {
        let req = VNClassifyImageRequest()
        try? VNImageRequestHandler(cgImage: img).perform([req])
        return (req.results ?? []).contains { $0.identifier == "bird" && $0.confidence >= minimoPajaro }
    }
}
