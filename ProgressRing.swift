//
//  ProgressRing.swift
//  Proyecto
//
//  Created by Fernanda Isabel Esquivel Garza on 18/09/25.
//
import SwiftUI

/// Anillo de progreso (0...1) con fondo para evitar “corte” blanco
struct ProgressRing: View {
    var progress: Double
    var lineWidth: CGFloat = 18
    var baseColor: Color = .blue

    private var clamped: Double { min(max(progress, 0), 1) }

    var body: some View {
        ZStack {
            // Fondo sólido del color del sistema (tapa cualquier franja)
            Circle().fill(Color(.systemBackground))

            // Base del anillo
            Circle().stroke(baseColor.opacity(0.15), lineWidth: lineWidth)

            // Progreso
            Circle()
                .trim(from: 0, to: clamped)
                .stroke(
                    baseColor,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.35), value: clamped)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Progreso")
        .accessibilityValue("\(Int(clamped * 100))%")
    }
}
