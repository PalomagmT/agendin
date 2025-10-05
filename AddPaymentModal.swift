//
//  AddPaymentModal.swift
//  Proyecto
//
//  Created by Fernanda Isabel Esquivel Garza on 18/09/25.
//
import SwiftUI

enum PaymentKind: CaseIterable {
    case subscription, oneTime, friendDebt
    var title: String {
        switch self {
        case .subscription: return "Suscripción"
        case .oneTime:      return "Único"
        case .friendDebt:   return "Deuda a amigo"
        }
    }
}

enum PaymentCategory: CaseIterable {
    case services, entertainment, groceries, transport, others
    var title: String {
        switch self {
        case .services:      return "Servicios"
        case .entertainment: return "Entretenimiento"
        case .groceries:     return "Supermercado"
        case .transport:     return "Transporte"
        case .others:        return "Otros"
        }
    }
}

enum RepeatCycle: CaseIterable {
    case none, weekly, monthly, yearly
    var title: String {
        switch self {
        case .none:    return "No repetir"
        case .weekly:  return "Semanal"
        case .monthly: return "Mensual"
        case .yearly:  return "Anual"
        }
    }
}

struct AddPaymentModal: View {
    var themeColor: Color

    var onCancel: () -> Void
    var onSave: () -> Void

    @State private var name: String = ""
    @State private var amount: String = ""
    @State private var type: PaymentKind = .subscription
    @State private var date: Date = .now
    @State private var category: PaymentCategory = .services
    @State private var repeats: RepeatCycle = .none
    @State private var reminderOn: Bool = true
    @State private var reminderDays: Int = 1
    @State private var shared: Bool = false
    @State private var notes: String = ""

    private var themeDark: Color { themeColor.opacity(0.95) }
    private var fieldBg: Color { Color.white.opacity(0.10) }
    private var fieldStroke: Color { Color.white.opacity(0.22) }

    var body: some View {
        GeometryReader { geo in
            let maxWidth  = min(geo.size.width - 24, 520)
            let maxHeight = min(geo.size.height * 0.86, 740)

            VStack {
                VStack(spacing: 18) {
                    
                    HStack {
                        Button(action: onCancel) {
                            Image(systemName: "xmark")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(themeColor)
                                .frame(width: 34, height: 34)
                                .background(.ultraThinMaterial, in: Circle())
                        }
                        Spacer()
                        Text("Agregar pago")
                            .font(.system(size: 28, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                        Spacer()
                        Color.clear.frame(width: 34, height: 34)
                    }

                    ScrollView {
                        VStack(spacing: 16) {
                            groupLabel("Nombre")
                            field {
                                TextField("Ej. Internet Telmex", text: $name)
                                    .foregroundColor(.white)
                                    .font(.system(size: 18))
                                    .textInputAutocapitalization(.words)
                            }

                            groupLabel("Monto")
                            field {
                                TextField("$0.00", text: $amount)
                                    .foregroundColor(.white)
                                    .font(.system(size: 18))
                                    .keyboardType(.decimalPad)
                            }

                            groupLabel("Tipo")
                            field {
                                Picker("", selection: $type) {
                                    ForEach(PaymentKind.allCases, id: \.self) { t in
                                        Text(t.title).tag(t)
                                    }
                                }
                                .labelsHidden()
                                .tint(.white)
                            }

                            HStack { groupLabel("Fecha"); Spacer() }
                            field {
                                DatePicker("", selection: $date, displayedComponents: .date)
                                    .labelsHidden()
                                    .tint(.white)
                                    .colorScheme(.dark)
                            }

                            groupLabel("Categoría")
                            field {
                                Picker("", selection: $category) {
                                    ForEach(PaymentCategory.allCases, id: \.self) { c in
                                        Text(c.title).tag(c)
                                    }
                                }
                                .labelsHidden()
                                .tint(.white)
                            }

                            groupLabel("Repetir")
                            field {
                                Picker("", selection: $repeats) {
                                    ForEach(RepeatCycle.allCases, id: \.self) { r in
                                        Text(r.title).tag(r)
                                    }
                                }
                                .labelsHidden()
                                .tint(.white)
                            }

                            Toggle(isOn: $reminderOn) {
                                Text("Recordatorio")
                                    .foregroundColor(.white)
                                    .font(.system(size: 18))
                            }
                            .tint(.white)

                            if reminderOn {
                                HStack {
                                    Text("Avisar con")
                                        .foregroundColor(.white.opacity(0.9))
                                    Spacer()
                                    Stepper(value: $reminderDays, in: 0...7) {
                                        Text("\(reminderDays) día(s) antes")
                                            .foregroundColor(.white)
                                    }
                                    .tint(.white)
                                }
                                .font(.system(size: 18))
                            }

                            Toggle(isOn: $shared) {
                                Text("Pago compartido")
                                    .foregroundColor(.white)
                                    .font(.system(size: 18))
                            }
                            .tint(.white)

                            if shared {
                                field {
                                    HStack {
                                        Image(systemName: "person.2.fill")
                                        Text("Paloma, Juan (ejemplo)")
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                    }
                                    .foregroundColor(.white.opacity(0.95))
                                }
                            }

                            groupLabel("Notas")
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(fieldBg)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(fieldStroke, lineWidth: 1)
                                )
                                .overlay(
                                    TextEditor(text: $notes)
                                        .scrollContentBackground(.hidden)
                                        .foregroundColor(.white)
                                        .font(.system(size: 18))
                                        .padding(10)
                                )
                                .frame(minHeight: 120, maxHeight: 200)
                        }
                        .padding(.bottom, 8)
                    }
                    .frame(maxHeight: maxHeight - 132)

                    // Botones
                    HStack(spacing: 14) {
                        Button(action: onCancel) {
                            Text("Cancelar")
                                .font(.system(size: 18, weight: .semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(.white.opacity(0.65), lineWidth: 1)
                                )
                        }
                        .foregroundColor(.white)

                        Button(action: onSave) {
                            Text("Guardar")
                                .font(.system(size: 18, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    LinearGradient(
                                        colors: [.white.opacity(0.92), .white.opacity(0.80)],
                                        startPoint: .top, endPoint: .bottom
                                    )
                                )
                                .foregroundColor(themeDark)
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .shadow(color: .black.opacity(0.25), radius: 10, y: 6)
                        }
                    }
                    .padding(.top, 4)
                }
                .padding(20)
                .frame(width: maxWidth, height: maxHeight)
                .background(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(themeColor)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(Color.white.opacity(0.15), lineWidth: 1) // borde sutil
                )
                .shadow(color: .black.opacity(0.35), radius: 30, y: 16)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.vertical, 8)
        }
    }

    private func groupLabel(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.white.opacity(0.95))
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func field<Inner: View>(@ViewBuilder _ inner: () -> Inner) -> some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(fieldBg)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(fieldStroke, lineWidth: 1)
            )
            .overlay(
                inner()
                    .padding(.horizontal, 12)
                    .frame(maxWidth: .infinity, minHeight: 56)
            )
            .frame(maxWidth: .infinity, minHeight: 56)
    }
}

