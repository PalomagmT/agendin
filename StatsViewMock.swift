//
//  StatsViewMock.swift
//  Proyecto
//
//  Created by Fernanda Isabel Esquivel Garza on 23/09/25.
//
import SwiftUI

// MARK: - Modelos para estadísticas
private enum ExpenseCategory: String, CaseIterable, Identifiable {
    case servicios = "Servicios"       // luz, agua, internet
    case renta     = "Renta"
    case comida    = "Comida"
    case transporte = "Transporte"
    case entretenimiento = "Entretenimiento"
    case salud     = "Salud"
    case educacion = "Educación"
    case otros     = "Otros"

    var id: String { rawValue }

    // Subcategorías útiles (puedes extender)
    var subitems: [String] {
        switch self {
        case .servicios: return ["Luz", "Agua", "Internet", "Gas"]
        case .comida: return ["Super", "Restaurante", "Cafetería"]
        case .transporte: return ["Gasolina", "Uber/Taxi", "Mantenimiento"]
        case .entretenimiento: return ["Streaming", "Cine", "Eventos"]
        case .salud: return ["Medicina", "Consultas", "Seguro"]
        case .educacion: return ["Cursos", "Libros", "Suscripciones"]
        case .renta: return ["Renta"]
        case .otros: return ["Varios"]
        }
    }
}

private struct ExpenseRecord: Identifiable {
    let id = UUID()
    let date: Date
    let category: ExpenseCategory
    let subcategory: String
    let note: String
    let amount: Double
}

// MARK: - Helpers
private struct Money {
    static let formatter: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.locale = Locale(identifier: "es_MX")
        return f
    }()
    static func fmt(_ v: Double) -> String {
        Money.formatter.string(from: NSNumber(value: v)) ?? String(format: "$%.2f", v)
    }
}

private extension Date {
    func monthKey() -> String {
        let df = DateFormatter()
        df.locale = Locale(identifier: "es_MX")
        df.dateFormat = "MMM yyyy"
        return df.string(from: self).capitalized
    }
}

// MARK: - Vista principal
struct StatsViewMock: View {
    var themeColor: Color

    // Periodos rápidos
    private enum Period: String, CaseIterable, Identifiable {
        case month = "Este mes"
        case qtr   = "Últimos 3 meses"
        case year  = "Año actual"
        case all   = "Todo"
        var id: String { rawValue }
    }

    @State private var selectedPeriod: Period = .month
    @State private var showExportSheet = false

    // MOCK DATA (cámbialo por tus datos reales cuando tengas persistencia)
    @State private var records: [ExpenseRecord] = Self.makeMock()

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Filtros rápidos
                filterBar

                // Contenido scrolleable (tablas)
                ScrollView {
                    VStack(spacing: 24) {
                        summaryCards
                        categoryTable
                        monthlyBreakdown
                        // Puedes agregar más tablas aquí (por subcategoría, por notas, etc.)
                    }
                    .padding(.vertical, 16)
                }
            }
            .background(Color(.systemBackground))
            .navigationBarTitle("Estadísticas", displayMode: .inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button {
                            exportCSV()
                        } label: {
                            Label("Exportar CSV", systemImage: "square.and.arrow.up")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
        }
    }

    // MARK: - Componentes

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(Period.allCases) { p in
                    Button {
                        selectedPeriod = p
                    } label: {
                        Text(p.rawValue)
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(
                                (p == selectedPeriod ? themeColor.opacity(0.18) : Color.secondary.opacity(0.08)),
                                in: Capsule()
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
        }
        .background(themeColor.opacity(0.06))
    }

    // Tarjetas resumen (Total, Promedio, Máximo, Mínimo)
    private var summaryCards: some View {
        let data = filtered(records)
        let total = data.reduce(0) { $0 + $1.amount }
        let avg   = data.isEmpty ? 0 : total / Double(data.count)
        let max   = data.map(\.amount).max() ?? 0
        let min   = data.map(\.amount).min() ?? 0

        return LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            SummaryCard(title: "Gasto total", value: Money.fmt(total), tint: themeColor, icon: "sum")
            SummaryCard(title: "Promedio", value: Money.fmt(avg), tint: themeColor, icon: "function")
            SummaryCard(title: "Máximo", value: Money.fmt(max), tint: themeColor, icon: "arrow.up.circle")
            SummaryCard(title: "Mínimo", value: Money.fmt(min), tint: themeColor, icon: "arrow.down.circle")
        }
        .padding(.horizontal)
    }

    // Tabla por categoría (Total, % del total, # de gastos)
    private var categoryTable: some View {
        let data = filtered(records)
        let total = max(1e-9, data.reduce(0) { $0 + $1.amount }) // evitar división entre 0
        let grouped = Dictionary(grouping: data, by: \.category)
            .map { (cat, arr) in
                (cat, arr.reduce(0) { $0 + $1.amount }, arr.count)
            }
            .sorted { $0.1 > $1.1 } // ordenar por monto desc

        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Gasto por categoría").font(.title3.bold())
                Spacer()
            }
            .padding(.horizontal)

            // Encabezado tabla
            tableHeader(["Categoría", "Total", "%", "Reg."])

            // Filas
            VStack(spacing: 0) {
                ForEach(Array(grouped.enumerated()), id: \.offset) { _, row in
                    let (cat, sum, cnt) = row
                    tableRow([
                        cat.rawValue,
                        Money.fmt(sum),
                        String(format: "%.1f%%", (sum / total) * 100),
                        "\(cnt)"
                    ])
                }
            }
            .background(RoundedRectangle(cornerRadius: 14).fill(themeColor.opacity(0.06)))
            .padding(.horizontal)
        }
    }

    // Desglose mensual (Mes, Total, #Reg.)
    private var monthlyBreakdown: some View {
        let data = filtered(records)
        let grouped = Dictionary(grouping: data, by: { $0.date.monthKey() })
            .map { (month, arr) in
                (month, arr.reduce(0) { $0 + $1.amount }, arr.count)
            }
            .sorted { $0.0 < $1.0 } // por mes ascendente

        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Desglose mensual").font(.title3.bold())
                Spacer()
            }
            .padding(.horizontal)

            // Encabezado tabla
            tableHeader(["Mes", "Total", "Reg."])

            // Filas
            VStack(spacing: 0) {
                ForEach(Array(grouped.enumerated()), id: \.offset) { _, row in
                    let (month, sum, cnt) = row
                    tableRow([month, Money.fmt(sum), "\(cnt)"])
                }
            }
            .background(RoundedRectangle(cornerRadius: 14).fill(themeColor.opacity(0.06)))
            .padding(.horizontal)
        }
    }

    // MARK: - Vistas de tabla genéricas

    private func tableHeader(_ titles: [String]) -> some View {
        HStack {
            ForEach(Array(titles.enumerated()), id: \.offset) { i, t in
                Text(t)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: i == 0 ? .leading : .trailing)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 6)
        .background(themeColor.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal)
    }

    private func tableRow(_ cols: [String]) -> some View {
        HStack {
            ForEach(Array(cols.enumerated()), id: \.offset) { i, c in
                Text(c)
                    .font(.subheadline)
                    .frame(maxWidth: .infinity, alignment: i == 0 ? .leading : .trailing)
                    .padding(.vertical, 8)
            }
        }
        .padding(.horizontal)
        .overlay(Divider().offset(y: 18), alignment: .bottom)
    }

    // MARK: - Lógica

    private func filtered(_ all: [ExpenseRecord]) -> [ExpenseRecord] {
        let cal = Calendar(identifier: .gregorian)
        let now  = Date()
        switch selectedPeriod {
        case .month:
            let comps = cal.dateComponents([.year, .month], from: now)
            let start = cal.date(from: comps)!
            let end   = cal.date(byAdding: .month, value: 1, to: start)!
            return all.filter { ($0.date >= start) && ($0.date < end) }
        case .qtr:
            if let start = cal.date(byAdding: .month, value: -2, to: cal.startOfMonth(now)) {
                return all.filter { $0.date >= start && $0.date <= now }
            }
            return all
        case .year:
            let comps = cal.dateComponents([.year], from: now)
            let start = cal.date(from: comps)!
            return all.filter { $0.date >= start && $0.date <= now }
        case .all:
            return all
        }
    }

    private func exportCSV() {
        // Genera un CSV simple de los registros filtrados (puedes ajustarlo a tus columnas favoritas)
        let df = DateFormatter()
        df.locale = Locale(identifier: "es_MX")
        df.dateFormat = "yyyy-MM-dd"

        let rows = filtered(records).map { r in
            [
                df.string(from: r.date),
                r.category.rawValue,
                r.subcategory,
                r.note.replacingOccurrences(of: ",", with: " "), // limpia comas
                String(format: "%.2f", r.amount)
            ].joined(separator: ",")
        }

        let header = "fecha,categoria,subcategoria,nota,monto"
        let csv = ([header] + rows).joined(separator: "\n")

        // Guarda en archivos temporales para compartir
        let filename = "gastos-\(Int(Date().timeIntervalSince1970)).csv"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        do {
            try csv.data(using: .utf8)?.write(to: url)
            // Usa un ShareLink rápido en iOS 16+
            let av = UIActivityViewController(activityItems: [url], applicationActivities: nil)
            // Presentar desde la escena principal:
            UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .first?.keyWindow?
                .rootViewController?
                .present(av, animated: true, completion: nil)
        } catch {
            print("Error al exportar CSV:", error.localizedDescription)
        }
    }

    // MARK: - Mock data
    private static func makeMock() -> [ExpenseRecord] {
        let cal = Calendar(identifier: .gregorian)
        func d(_ year:Int,_ month:Int,_ day:Int) -> Date {
            cal.date(from: DateComponents(year: year, month: month, day: day))!
        }
        let y = 2025
        return [
            .init(date: d(y, 9, 2),  category: .servicios, subcategory: "Luz", note: "CFE", amount: 420),
            .init(date: d(y, 9, 5),  category: .servicios, subcategory: "Internet", note: "Plan 200 Mbps", amount: 550),
            .init(date: d(y, 9, 7),  category: .comida, subcategory: "Super", note: "Despensa semanal", amount: 1250),
            .init(date: d(y, 9, 10), category: .renta, subcategory: "Renta", note: "Depto", amount: 8000),
            .init(date: d(y, 9, 12), category: .transporte, subcategory: "Gasolina", note: "Llenado tanque", amount: 950),
            .init(date: d(y, 9, 14), category: .entretenimiento, subcategory: "Streaming", note: "Membresía", amount: 199),
            .init(date: d(y, 8, 19), category: .servicios, subcategory: "Agua", note: "Agua mes", amount: 260),
            .init(date: d(y, 8, 22), category: .comida, subcategory: "Restaurante", note: "Cena familiar", amount: 780),
            .init(date: d(y, 8, 28), category: .salud, subcategory: "Medicina", note: "Farmacia", amount: 320),
            .init(date: d(y, 7, 3),  category: .educacion, subcategory: "Cursos", note: "Curso SwiftUI", amount: 499),
            .init(date: d(y, 7, 9),  category: .otros, subcategory: "Varios", note: "Regalo", amount: 350),
        ]
    }
}

// MARK: - Subvistas
private struct SummaryCard: View {
    let title: String
    let value: String
    let tint: Color
    let icon: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(tint)
                .frame(width: 34, height: 34)
                .background(tint.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.caption).foregroundStyle(.secondary)
                Text(value).font(.headline)
            }
            Spacer()
        }
        .padding(12)
        .background(tint.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

private extension Calendar {
    func startOfMonth(_ date: Date) -> Date {
        let comps = dateComponents([.year, .month], from: date)
        return self.date(from: comps)!
    }
}

