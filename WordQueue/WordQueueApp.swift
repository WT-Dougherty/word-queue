//
//  WordQueueApp.swift
//  WordQueue
//
//  Created by Will Dougherty on 1/14/26.
//

import SwiftUI

@main
struct WordQueueApp: App {
    let persistenceController = PersistenceController.shared
    @StateObject private var dictionaryService = DictionaryService()
    @StateObject private var sessionStrategy: SessionStrategy

    init() {
        PersistenceController.shared.getOrCreateSession()
        PersistenceController.shared.save()
        _sessionStrategy = StateObject(
            wrappedValue: SessionStrategy(persistenceController: .shared)
        )
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .environmentObject(sessionStrategy)
                .environmentObject(dictionaryService)
        }
    }
}
