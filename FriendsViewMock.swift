//
//  FriendsViewMock.swift
//  Proyecto
//
//  Created by Fernanda Isabel Esquivel Garza on 18/09/25.
//

import SwiftUI

// MARK: - Modelos mock

private struct Friend: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let handle: String          // alias/indicador (mock)
}

private struct DebtItem: Identifiable {
    let id = UUID()
    let friend: Friend
    let concept: String
    let amount: String
    let due: String             // ej. "vence en 3 días"
    let youOwe: Bool            // true: tú debes, false: te deben
}

private struct SavingItem: Identifiable {
    let id = UUID()
    let friend: Friend
    let goal: String
    let progressText: String    // ej. "45% — $4,500 de $10,000"
    let progress: Double        // 0..1
}

private struct PaymentHistoryItem: Identifiable {
    let id = UUID()
    let date: Date
    let amount: Double
    let note: String?
}

// MARK: - Vista principal

struct FriendsViewMock: View {
    var themeColor: Color

    @State private var showFriendsList = false
    @State private var segment: Segment = .debts

    enum Segment: String, CaseIterable {
        case debts = "Deudas"
        case savings = "Ahorros"
    }

    // Amigos base
    private let pals: [Friend] = [
        .init(name: "Juan Pérez",  handle: "@juan"),
        .init(name: "Ana López",   handle: "@ana"),
        .init(name: "Luis García", handle: "@luis"),
        .init(name: "Mara Díaz",   handle: "@mara")
    ]

    // Deudas (mock variado)
    private var debts: [DebtItem] {
        [
            .init(friend: pals[0], concept: "Cena viernes",    amount: "$200", due: "vence en 2 días", youOwe: true),
            .init(friend: pals[1], concept: "Uber aeropuerto", amount: "$180", due: "hace 1 día",      youOwe: false),
            .init(friend: pals[2], concept: "Boletos cine",    amount: "$160", due: "vence en 5 días", youOwe: true),
            .init(friend: pals[3], concept: "Super",           amount: "$320", due: "hace 3 días",      youOwe: false)
        ]
    }

    // Ahorros compartidos
    private var savings: [SavingItem] {
        [
            .init(friend: pals[1], goal: "Viaje CDMX", progressText: "45% — $4,500 de $10,000", progress: 0.45),
            .init(friend: pals[2], goal: "Laptop",     progressText: "18% — $1,800 de $10,000", progress: 0.18),
            .init(friend: pals[0], goal: "Vacaciones", progressText: "62% — $6,200 de $10,000", progress: 0.62)
        ]
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 12) {

                // Segment control: Deudas / Ahorros
                Picker("Segmento", selection: $segment) {
                    ForEach(Segment.allCases, id: \.self) { s in
                        Text(s.rawValue).tag(s)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                // Lista por segmento
                if segment == .debts {
                    List {
                        Section(header: Text("Deudas con amigos")) {
                            ForEach(debts) { d in
                                NavigationLink {
                                    DebtDetailView(item: d, tint: themeColor)
                                } label: {
                                    DebtRow(item: d, tint: themeColor)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                } else {
                    List {
                        Section(header: Text("Ahorros compartidos")) {
                            // Enumeramos para pasar initialIndex a GoalsViewMock
                            ForEach(Array(savings.enumerated()), id: \.element.id) { idx, s in
                                NavigationLink {
                                    // Abre tu GoalsViewMock en modo compartido
                                    GoalsViewMock(
                                        themeColor: themeColor,
                                        mode: .shared(friendName: s.friend.name),
                                        initialIndex: idx
                                    )
                                } label: {
                                    SavingRow(item: s, tint: themeColor)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Amigos")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showFriendsList = true
                    } label: {
                        Label("Lista de amigos", systemImage: "person.crop.circle.badge.plus")
                    }
                }
            }
        }
        .sheet(isPresented: $showFriendsList) {
            FriendsListSheet(themeColor: themeColor, friends: pals)
                .presentationDetents([.medium, .large])
        }
    }
}

// MARK: - Rows

private struct DebtRow: View {
    let item: DebtItem
    let tint: Color

    var body: some View {
        HStack(spacing: 12) {
            AvatarCircle(name: item.friend.name, tint: tint)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(item.friend.name).font(.headline)
                    Spacer()
                    Text(item.amount).font(.headline)
                }
                Text(item.concept).foregroundStyle(.secondary)

                HStack(spacing: 6) {
                    CapsuleLabel(text: item.youOwe ? "Tú debes" : "Te deben",
                                 bg: (item.youOwe ? Color.red : Color.green).opacity(0.12),
                                 fg: (item.youOwe ? Color.red : Color.green))
                    CapsuleLabel(text: item.due,
                                 bg: tint.opacity(0.10),
                                 fg: .secondary)
                }
            }
        }
        .padding(.vertical, 6)
    }
}

private struct SavingRow: View {
    let item: SavingItem
    let tint: Color

    var body: some View {
        HStack(spacing: 12) {
            AvatarCircle(name: item.friend.name, tint: tint)

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(item.friend.name).font(.headline)
                    Spacer()
                    Text(item.goal).font(.subheadline).foregroundStyle(.secondary)
                }

                // Barra de progreso simple
                VStack(alignment: .leading, spacing: 4) {
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(tint.opacity(0.15))
                            .frame(height: 10)
                        RoundedRectangle(cornerRadius: 8)
                            .fill(tint)
                            .frame(width: max(0, min(1, item.progress)) * 160, height: 10)
                    }
                    Text(item.progressText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 6)
    }
}

// MARK: - Friends list sheet

private struct FriendsListSheet: View {
    var themeColor: Color
    var friends: [Friend]

    @State private var query = ""

    var body: some View {
        NavigationView {
            VStack {
                // Buscador (mock)
                HStack {
                    Image(systemName: "magnifyingglass")
                    TextField("Buscar amigo", text: $query)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
                .padding(10)
                .background(themeColor.opacity(0.18))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding([.horizontal, .top])

                List {
                    ForEach(filteredFriends) { f in
                        HStack(spacing: 12) {
                            AvatarCircle(name: f.name, tint: themeColor)
                            VStack(alignment: .leading) {
                                Text(f.name).font(.headline)
                                Text(f.handle).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "plus.circle.fill")
                                .foregroundStyle(themeColor)
                        }
                        .padding(.vertical, 4)
                    }
                }
                .listStyle(.plain)
            }
            .navigationTitle("Lista de amigos")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        // Acción mock: agregar amigo
                    } label: {
                        Label("Agregar", systemImage: "person.badge.plus")
                    }
                }
            }
        }
    }

    private var filteredFriends: [Friend] {
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return friends
        }
        return friends.filter {
            $0.name.localizedCaseInsensitiveContains(query) ||
            $0.handle.localizedCaseInsensitiveContains(query)
        }
    }
}

// MARK: - Detalle: Deuda con historial y pago

private struct DebtDetailView: View {
    let item: DebtItem
    let tint: Color

    @State private var history: [PaymentHistoryItem] = [
        .init(date: Calendar.current.date(byAdding: .day, value: -10, to: Date())!, amount: 50, note: "Abono inicial"),
        .init(date: Calendar.current.date(byAdding: .day, value: -5, to: Date())!, amount: 30, note: "Transferencia")
    ]

    @State private var payAmount: String = ""
    @State private var showPaidAlert = false

    var body: some View {
        List {
            Section {
                HStack {
                    AvatarCircle(name: item.friend.name, tint: tint)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.friend.name).font(.headline)
                        Text(item.concept).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text(item.amount).font(.headline)
                }

                HStack(spacing: 8) {
                    CapsuleLabel(text: item.youOwe ? "Tú debes" : "Te deben",
                                 bg: (item.youOwe ? Color.red : Color.green).opacity(0.12),
                                 fg: (item.youOwe ? Color.red : Color.green))
                    CapsuleLabel(text: item.due,
                                 bg: tint.opacity(0.10),
                                 fg: .secondary)
                }
            } header: {
                Text("Resumen")
            }

            Section {
                ForEach(history) { h in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(format(amount: h.amount)).font(.headline)
                            Spacer()
                            Text(h.date, style: .date)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        if let note = h.note, !note.isEmpty {
                            Text(note).font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            } header: {
                Text("Historial de abonos")
            }

            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Pagar una cantidad")
                        .font(.subheadline.bold())

                    HStack {
                        Text("$")
                        TextField("0.00", text: $payAmount)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(.roundedBorder)
                    }

                    Button {
                        registerPayment()
                    } label: {
                        Label("Pagar", systemImage: "creditcard.fill")
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(!isValidAmount)
                }
                .padding(.vertical, 6)
            }
        }
        .navigationTitle("Deuda")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Pago registrado", isPresented: $showPaidAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Se añadió el abono al historial (mock).")
        }
    }

    private var isValidAmount: Bool {
        Double(payAmount.replacingOccurrences(of: ",", with: ".")) ?? -1 > 0
    }

    private func registerPayment() {
        guard let amt = Double(payAmount.replacingOccurrences(of: ",", with: ".")), amt > 0 else { return }
        let new = PaymentHistoryItem(date: Date(), amount: amt, note: "Pago manual")
        history.insert(new, at: 0)
        payAmount = ""
        showPaidAlert = true
    }

    private func format(amount: Double) -> String {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencyCode = Locale.current.currency?.identifier ?? "MXN"
        return f.string(from: NSNumber(value: amount)) ?? "$\(amount)"
    }
}

// MARK: - Componentes pequeños

private struct AvatarCircle: View {
    let name: String
    let tint: Color

    var initials: String {
        let parts = name.split(separator: " ")
        let first = parts.first?.first.map(String.init) ?? ""
        let last  = (parts.count > 1 ? parts[1].first.map(String.init) : "") ?? ""
        return (first + last).uppercased()
    }

    var body: some View {
        Text(initials)
            .font(.subheadline.weight(.bold))
            .foregroundStyle(tint)
            .frame(width: 34, height: 34)
            .background(tint.opacity(0.15))
            .clipShape(Circle())
    }
}

private struct CapsuleLabel: View {
    let text: String
    let bg: Color
    let fg: Color

    var body: some View {
        Text(text)
            .font(.caption)
            .padding(.vertical, 4)
            .padding(.horizontal, 8)
            .background(bg)
            .foregroundStyle(fg)
            .clipShape(Capsule())
    }
}
