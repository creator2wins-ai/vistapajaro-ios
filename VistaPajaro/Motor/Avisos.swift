import UserNotifications
import UIKit

/// Avisos locales. Con la app abierta se muestran como banner gracias al delegado.
enum Avisos {
    private static let delegado = Delegado()

    static func pedirPermiso() {
        let c = UNUserNotificationCenter.current()
        c.delegate = delegado
        c.requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    static func enviar(especie: String, confianza: Float, foto: UIImage) {
        let contenido = UNMutableNotificationContent()
        contenido.title = "\(especie) en el jardín"
        contenido.body = "Confianza \(Int(confianza * 100))%"
        contenido.sound = .default
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID()).jpg")
        if let d = foto.jpegData(compressionQuality: 0.85), (try? d.write(to: url)) != nil,
           let adjunto = try? UNNotificationAttachment(identifier: "foto", url: url) {
            contenido.attachments = [adjunto]
        }
        UNUserNotificationCenter.current().add(
            UNNotificationRequest(identifier: UUID().uuidString, content: contenido, trigger: nil))
    }

    final class Delegado: NSObject, UNUserNotificationCenterDelegate {
        func userNotificationCenter(_ c: UNUserNotificationCenter, willPresent n: UNNotification,
                                    withCompletionHandler h: @escaping (UNNotificationPresentationOptions) -> Void) {
            h([.banner, .sound, .list])
        }
    }
}
