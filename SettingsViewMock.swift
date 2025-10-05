//
//  SettingsViewMock.swift
//  Proyecto
//
//  Created by Fernanda Isabel Esquivel Garza on 18/09/25.
//

import SwiftUI

struct SettingsViewMock: View {
    var themeColor: Color
    @State private var showAccount = true
    @State private var showSecurity = false
    @State private var showPayments = false
    @State private var showNotifs = false
    @State private var showCalendar = false
    @State private var showGoals = false
    @State private var showTheme = false

    var body: some View {
        NavigationView {
            List {
                // Cuenta
                DisclosureGroup("Cuenta", isExpanded: $showAccount) {
                    LabeledContent("Nombre", value: "Paloma Garza")
                    LabeledContent("Correo", value: "paloma@email.com")
                    LabeledContent("ID de cuenta", value: "#4589321")
                    LabeledContent("Teléfono", value: "+52 81 1234 5678")
                }

                // Seguridad
                DisclosureGroup("Seguridad", isExpanded: $showSecurity) {
                    Label("Cambiar contraseña", systemImage: "key")
                    HStack { Text("PIN de acceso"); Spacer(); Text("••••") }
                    Toggle("FaceID / Huella", isOn: .constant(true))
                    Toggle("Autenticación en dos pasos", isOn: .constant(true))
                }

                // Pagos vinculados
                DisclosureGroup("Pagos vinculados", isExpanded: $showPayments) {
                    Label("Netflix — ****4582", systemImage: "play.rectangle")
                    Label("Spotify — PayPal", systemImage: "music.note")
                    Label("Disney+ — ****0098", systemImage: "tv")
                    Label("Uber — ****1122", systemImage: "car.side")
                    Button("Agregar otro servicio") {}
                }

                // Notificaciones
                DisclosureGroup("Notificaciones", isExpanded: $showNotifs) {
                    Toggle("Activar notificaciones", isOn: .constant(true))
                    LabeledContent("Tono de notificación", value: "Predeterminado")
                    Picker("Recordatorios anticipados", selection: .constant(1)) {
                        Text("1 día antes").tag(1)
                        Text("2 días antes").tag(2)
                    }
                    .pickerStyle(.segmented)
                }

                // Avisos de calendario
                DisclosureGroup("Avisos de calendario", isExpanded: $showCalendar) {
                    Toggle("Recordar pagos mensuales", isOn: .constant(true))
                    Toggle("Avisos semanales de metas", isOn: .constant(true))
                    Toggle("Notificar deudas con amigos", isOn: .constant(false))
                }

                // Metas de ahorro (lista)
                DisclosureGroup("Metas de ahorro", isExpanded: $showGoals) {
                    HStack { Text("Laptop"); Spacer(); Text("30%") }
                    HStack { Text("Carro"); Spacer(); Text("16%") }
                    HStack { Text("Vacaciones"); Spacer(); Text("17%") }
                    Button("Agregar nueva meta") {}
                }

                // Tema de la app
                DisclosureGroup("Tema de la app", isExpanded: $showTheme) {
                    HStack {
                        Circle().fill(themeColor).frame(width: 22)
                        Text("Celeste (actual)")
                        Spacer()
                        Image(systemName: "checkmark")
                    }
                    HStack {
                        Circle().fill(Color.green).frame(width: 22)
                        Text("Verde")
                    }
                    HStack {
                        Circle().fill(Color.purple).frame(width: 22)
                        Text("Morado")
                    }
                    HStack {
                        Circle().fill(Color.black).frame(width: 22)
                        Text("Oscuro")
                    }
                }
            }
            .navigationTitle("Configuración")
        }
    }
}
