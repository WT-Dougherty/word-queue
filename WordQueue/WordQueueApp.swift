//
//  WordQueueApp.swift
//  WordQueue
//
//  Created by Will Dougherty on 1/14/26.
//

import SwiftUI

@main
struct WordQueueApp: App {
    // TODO: add routing logic for case when less than 5 active words
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}

