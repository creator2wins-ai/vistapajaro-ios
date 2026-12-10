import SwiftUI

struct FilaAvistamiento: View {
    let avistamiento: Avistamiento
    var body: some View {
        HStack(spacing: 14) {
            Image(uiImage: avistamiento.recorte).resizable().scaledToFill()
                .frame(width: 60, height: 60)
                .clipShape(RoundedRectangle(cornerRadius: Estilo.radioBoton, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text(avistamiento.especie).font(.headline)
                if let c = avistamiento.nombreCientifico {
                    Text(c).font(.caption).italic().foregroundStyle(.secondary)
                }
                Text(avistamiento.fecha.formatted(date: .omitted, time: .shortened))
                    .font(.caption2).monospacedDigit().foregroundStyle(.tertiary)
            }
            Spacer()
            Text("\(Int(avistamiento.confianza * 100))%")
                .font(.subheadline.weight(.semibold)).monospacedDigit()
                .foregroundStyle(Estilo.acento)
                .padding(.horizontal, 10).padding(.vertical, 5).pildoraCristal()
        }
        .padding(12).tarjetaCristal()
    }
}

#Preview { FilaAvistamiento(avistamiento: BirdSpeciesMock.avistamientos[0]).padding().background(Estilo.fondo) }
