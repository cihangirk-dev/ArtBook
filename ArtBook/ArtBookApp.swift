//
//  ArtBookApp.swift
//  ArtBook
//
//  Created by Cihangir Kankaya on 21.10.2025.
//

import SwiftUI

@main
struct ArtBookApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
