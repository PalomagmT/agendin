//
//  GoalsViewMock.swift
//  Proyecto
//
//  Created by Fernanda Isabel Esquivel Garza on 18/09/25.
//
//
//  GoalsViewMock.swift
//  Proyecto
//
//  Created by Fernanda Isabel Esquivel Garza on 18/09/25.
//
import SwiftUI

// MARK: - Modo de uso
enum GoalsViewMode: Equatable {
    case personal
    case shared(friendName: String? = nil) // Para usar cuando vengas desde Amigos
}

struct GoalsViewMock: View {
    var themeColor: Color
    var mode: GoalsViewMode = .personal
    var initialIndex: Int = 0   // por si quieres abrir en una meta específica

    // Lista de metas simuladas
    private let goals: [(title: String, saved: Int, total: Int, progress: Double)] = [
        ("Comprar Laptop", 3000, 10000, 0.3),
        ("Viaje a Cancún", 5000, 15000, 0.33),
        ("Fondo Emergencia", 12000, 20000, 0.6)
    ]

    @State private var selection: Int = 0

    init(themeColor: Color,
         mode: GoalsViewMode = .personal,
         initialIndex: Int = 0)
    {
        self.themeColor = themeColor
        self.mode = mode
        let maxIndex = max(0, goals.count - 1)
        let clamped = min(max(0, initialIndex), maxIndex)
        self.initialIndex = clamped
        _selection = State(initialValue: clamped)
    }

    var body: some View {
        NavigationStack {
            TabView(selection: $selection) {
                ForEach(goals.indices, id: \.self) { index in
                    SavingsGoalCardView(
                        themeColor: themeColor,
                        title: goals[index].title,
                        saved: goals[index].saved,
                        total: goals[index].total,
                        progress: goals[index].progress,
                        mode: mode
                    )
                    .padding(.vertical, 10)
                    .tag(index)
                }
            }
            .tabViewStyle(.page)
            .indexViewStyle(.page(backgroundDisplayMode: .automatic))
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var navigationTitle: String {
        switch mode {
        case .personal: "Metas de ahorro"
        case .shared:   "Meta de ahorro compartida"
        }
    }
}

// MARK: - Subvista para cada meta (renombrada)
fileprivate struct SavingsGoalCardView: View {
    var themeColor: Color
    var title: String
    var saved: Int
    var total: Int
    var progress: Double
    var mode: GoalsViewMode = .personal

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {

                // Etiqueta de compartida (solo en modo shared)
                if case let .shared(friendName) = mode {
                    HStack(spacing: 8) {
                        Label("Compartida", systemImage: "person.2.fill")
                            .font(.caption.bold())
                            .padding(.vertical, 6)
                            .padding(.horizontal, 10)
                            .background(themeColor.opacity(0.18))
                            .clipShape(Capsule())
                        if let name = friendName, !name.isEmpty {
                            Text("con \(name)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                    }
                    .padding(.horizontal)
                
                }
                    

                ZStack {
                    ProgressRing(progress: progress, lineWidth: 18, baseColor: themeColor)
                        .frame(width: 180, height: 180)
                    VStack(spacing: 8) {
                        Image(systemName: "piggy.bank.fill")
                            .font(.system(size: 56))
                            .foregroundStyle(.pink)
                        Text("\(Int(progress * 100))%")
                            .font(.title2.bold())
                            
                    }
                }
                .padding(.top, 40)

                Text("¡Vas por buen camino!")
                    .foregroundStyle(.secondary)

                VStack(spacing: 8) {
                    Text("Meta: \(title)").font(.title3.bold())
                    Text("Ahorrado: $\(saved)")
                    Text("Meta total: $\(total)").foregroundStyle(.secondary)
                }

                // Botones de muestra (sin acción real)
                VStack(spacing: 10) {
                    Button(mode == .personal ? "Abonar al ahorro" : "Abonar al ahorro compartido") {}
                        .buttonStyle(.borderedProminent)

                    Button(mode == .personal ? "Quitar ahorro" : "Quitar ahorro (tu parte)") {}
                        .buttonStyle(.bordered)

                    Button("Editar meta") {}
                        .buttonStyle(.bordered)
                }
                .padding(.top, 8)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal)
        }
    }
}

// MARK: - Vista Previa
#Preview {
    GoalsViewMock(themeColor: .blue)
}
