//
//  NotificationsSheetMock.swift
//  Proyecto
//
//  Created by Fernanda Isabel Esquivel Garza on 18/09/25.
//

import SwiftUI

struct NotificationsSheetMock: View {
    @Binding var filter: NotificationListType
    @State private var localFilter: NotificationListType = .upcoming

    private let upcoming: [(icon: String, title: String, subtitle: String)] = [
        ("creditcard", "Próximo pago", "Gym vence mañana"),
        ("bolt", "Recibo de luz", "$60 vence en 2 días"),
        ("globe", "Internet Telmex", "Paga antes del 19")
    ]

    private let past: [(icon: String, title: String, subtitle: String)] = [
        ("checkmark.circle", "Pago realizado", "Gym — $25 (ayer)"),
        ("checkmark.circle", "Pago realizado", "Luz — $60 (hace 5 días)"),
        ("clock.arrow.circlepath", "Recordatorio vencido", "Internet — no pagado a tiempo")
    ]

    var body: some View {
        NavigationView {
            VStack {
                Picker("Filtro", selection: $localFilter) {
                    Text("Próximas").tag(NotificationListType.upcoming)
                    Text("Pasadas").tag(NotificationListType.past)
                }
                .pickerStyle(.segmented)
                .padding([.horizontal, .top])

                List {
                    ForEach(currentList(), id: \.title) { item in
                        NotiRow(icon: item.icon, title: item.title, subtitle: item.subtitle)
                    }
                }
                .listStyle(.plain)
            }
            .navigationTitle("Notificaciones")
        }
        .onAppear { localFilter = filter }
        // ✅ Sintaxis nueva de iOS 17 (dos parámetros)
        .onChange(of: localFilter) { _, newValue in
            filter = newValue
        }
    }

    private func currentList() -> [(icon: String, title: String, subtitle: String)] {
        return localFilter == .upcoming ? upcoming : past
    }
}

struct NotiRow: View {
    let icon: String
    let title: String
    let subtitle: String
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon).foregroundStyle(.blue).frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline)
                Text(subtitle).foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(.vertical, 6)
    }
}
