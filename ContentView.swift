//
//  ContentView.swift
//  Proyecto
//
//  Created by Fernanda Isabel Esquivel Garza on 18/09/25.
//

import SwiftUI

struct ContentView: View {
    @State private var showNotifications = false
    @State private var notifFilter: NotificationListType = .upcoming

    private let themeColor = Color(red: 0.20, green: 0.45, blue: 0.90)

    var body: some View {
        TabView {
            // Calendario
            CalendarViewMock(
                themeColor: themeColor,
                showNotifications: $showNotifications,
                notifFilter: $notifFilter
            )
            .tabItem { Label("Calendario", systemImage: "calendar") }

        
            StatsViewMock(themeColor: themeColor)
                .tabItem { Label("Estadísticas", systemImage: "chart.bar.doc.horizontal") }

            
            FriendsViewMock(themeColor: themeColor)
                .tabItem { Label("Amigos", systemImage: "person.2.fill") }

            
            GoalsViewMock(themeColor: themeColor)
                .tabItem { Label("Metas", systemImage: "target") }

            
            SettingsViewMock(themeColor: themeColor)
                .tabItem { Label("Ajustes", systemImage: "gearshape") }
        }
        .tint(themeColor) // aplica el color del tema a tabs y controles
        .sheet(isPresented: $showNotifications) {
            NotificationsSheetMock(filter: $notifFilter)
        }
    }
}

// Preview opcional
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        // Mocks para compilar el preview sin dependencias reales
        ContentView()
    }
}

