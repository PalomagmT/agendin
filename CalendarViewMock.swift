//
//  CalendarViewMock.swift
//  Proyecto
//
//  Created by Fernanda Isabel Esquivel Garza on 18/09/25.
//
import SwiftUI

// ==== MODELOS LOCALES (solo para esta vista) ====
fileprivate struct MockExpense: Identifiable {
    let id = UUID()
    let label: String
    let amount: String
}

fileprivate struct FriendShare: Identifiable {
    let id = UUID()
    let name: String
    let subtitle: String
    let icon: String
}

// =================================================

struct CalendarViewMock: View {
    var themeColor: Color
    @Binding var showNotifications: Bool
    @Binding var notifFilter: NotificationListType

    @State private var selectedDay: Int? = nil
    @State private var showAddPayment: Bool = false

    private let displayYear  = 2025
    private let displayMonth = 9

    // Datos mock
    private let mockExpenses: [MockExpense] = [
        .init(label: "17  •  Gym Membership", amount: "$25"),
        .init(label: "18  •  Utilities",      amount: "$60"),
        .init(label: "19  •  Internet",       amount: "$50"),
        .init(label: "22  •  Music Streaming",amount: "$10")
    ]

    private let friends: [FriendShare] = [
        .init(name: "Juan",  subtitle: "Deuda $200",  icon: "person.fill"),
        .init(name: "Ana",   subtitle: "Ahorro 45%",  icon: "person.crop.circle"),
        .init(name: "Luis",  subtitle: "Deuda $80",   icon: "person.2.fill"),
        .init(name: "Mara",  subtitle: "Ahorro 20%",  icon: "person.text.rectangle.fill")
    ]

    var body: some View {
        NavigationView {
            ZStack {
                VStack(spacing: 0) {
                    
                    // ====== HEADER con AGENDI ======
                    ZStack {
                        themeColor
                        
                        // botón notificaciones
                        HStack {
                            Spacer()
                            Button {
                                showNotifications = true
                            } label: {
                                Image(systemName: "bell")
                                    .font(.title2)
                                    .foregroundColor(.white)
                            }
                        }
                        .padding(.horizontal)
                        
                        // Título centrado
                        VStack(spacing: 2) {
                            Text("AGENDIN")
                                .font(.system(size: 28, weight: .heavy, design: .rounded))
                                .foregroundStyle(.white)
                            Text("Septiembre \(displayYear)")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.85))
                        }
                    }
                    .frame(height: 60)
                    // =================================
                    
                    // === CONTENIDO SCROLLEABLE ===
                    ScrollView(.vertical, showsIndicators: true) {
                        VStack(spacing: 24) {
                            // Encabezados de días
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 12) {
                                ForEach(["D","L","M","X","J","V","S"], id: \.self) { d in
                                    Text(d)
                                        .font(.headline)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.horizontal)
                            
                            // Días del mes
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 18) {
                                ForEach(1..<31) { day in
                                    Button {
                                        selectedDay = day
                                    } label: {
                                        Text("\(day)")
                                            .frame(maxWidth: .infinity)
                                            .padding(8)
                                            .background(
                                                (day == selectedDay ? themeColor.opacity(0.6) : .clear),
                                                in: Circle()
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal)
                            
                            // Próximos pagos
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Próximos pagos")
                                    .font(.title3.bold())
                                    .padding(.horizontal)
                                
                                VStack(spacing: 10) {
                                    ForEach(mockExpenses) { row in
                                        HStack {
                                            Text(row.label)
                                            Spacer()
                                            Text(row.amount).fontWeight(.semibold)
                                        }
                                        .padding(.horizontal)
                                        .padding(.vertical, 6)
                                    }
                                }
                            }
                            
                            // Amigos compartidos
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Amigos")
                                    .font(.title3.bold())
                                    .padding(.horizontal)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        ForEach(friends) { f in
                                            FriendCard(friend: f, tint: themeColor)
                                        }
                                    }
                                    .padding(.horizontal)
                                }
                            }
                            .padding(.bottom, 8)
                        }
                        .padding(.top, 8)
                        .padding(.bottom, 16)
                    }
                }
                
                // === MODALES ===
                if let day = selectedDay {
                    Color.black.opacity(0.85)
                        .ignoresSafeArea()
                        .onTapGesture { selectedDay = nil }
                    
                    DayEmptyPaymentModal(
                        title: formattedLongDate(day: day),
                        onAdd: {
                            selectedDay = nil
                            showAddPayment = true
                        },
                        onClose: { selectedDay = nil }
                    )
                    .padding(.horizontal, 24)
                }
                
                if showAddPayment {
                    // Fondo oscuro detrás del modal
                    Color.black.opacity(0.75)   // ⬅️ más fuerte para resaltar el modal
                        .ignoresSafeArea()
                        .onTapGesture { showAddPayment = false }

                    // El modal en sí
                    AddPaymentModal(
                        themeColor: themeColor,
                        onCancel: { showAddPayment = false },
                        onSave:   { showAddPayment = false }
                    )
                    .padding(.horizontal, 20)
                }
                
            }
            .background(Color(.systemBackground))
            .navigationBarHidden(true)
        }
    }

    // MARK: - Helpers
    private func formattedLongDate(day: Int) -> String {
        var comps = DateComponents()
        comps.year = displayYear
        comps.month = displayMonth
        comps.day = day
        let cal = Calendar(identifier: .gregorian)
        guard let date = cal.date(from: comps) else { return "—" }

        let df = DateFormatter()
        df.locale = Locale(identifier: "es_MX")
        df.calendar = cal
        df.dateFormat = "EEEE d 'de' MMMM"

        let raw = df.string(from: date)
        return raw.prefix(1).uppercased() + raw.dropFirst()
    }

    private func safeAreaInset() -> CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows.first?.safeAreaInsets.top ?? 20
    }
}

// MARK: - Card amigos
fileprivate struct FriendCard: View {
    let friend: FriendShare
    let tint: Color

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: friend.icon)
                .font(.headline)
                .foregroundStyle(tint)
                .frame(width: 28, height: 28)
                .background(tint.opacity(0.12))
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(friend.name).font(.subheadline.weight(.semibold))
                Text(friend.subtitle).font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 12)
        .background(tint.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - Modal iOS
fileprivate struct DayEmptyPaymentModal: View {
    let title: String
    var onAdd: () -> Void
    var onClose: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            HStack {
                Spacer()
                Button(action: onClose) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .foregroundStyle(.white.opacity(0.9))
                }
            }

            Text(title)
                .font(.title2.bold())
                .multilineTextAlignment(.center)
                .foregroundColor(.white)

            Image(systemName: "creditcard")
                .font(.system(size: 56, weight: .regular))
                .foregroundStyle(.white.opacity(0.9))

            Text("Aún no hay pagos próximos")
                .font(.title3.weight(.semibold))
                .multilineTextAlignment(.center)
                .padding(.top, 4)
                .foregroundColor(.white)

            Button(action: onAdd) {
                Text("Agregar pago")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.white.opacity(0.15))
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .buttonStyle(.plain)
            .padding(.top, 6)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.blue)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.3), lineWidth: 1)
        )
    }
}

#Preview {
    // Colores de tu tema (ajusta si quieres otro)
    let theme = Color(red: 0.60, green: 0.80, blue: 0.95)
    return CalendarViewMock(
        themeColor: theme,
        showNotifications: .constant(false),
        notifFilter: .constant(.upcoming)
    )
}
