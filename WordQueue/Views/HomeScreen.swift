//
//  HomeScreen.swift
//  WordQueue
//
//  Created by Will Dougherty on 1/14/26.
//

import SwiftUI

struct HomeScreen: View {
    @EnvironmentObject private var sessionStrategy: SessionStrategy

    @State private var isStudying = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("WordQueue")
                    .font(.largeTitle)
                    .bold()

                Button {
                    sessionStrategy.loadSession()
                    isStudying = true
                } label: {
                    Text("Start Session")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal)
                .navigationDestination(isPresented: $isStudying) {
                    FlashcardFront()
                }

                NavigationLink("Manage Words", destination: WordManagementScreen())
                    .buttonStyle(.bordered)

                NavigationLink("Learned Words", destination: LearnedWordsScreen())
                    .buttonStyle(.bordered)
            }
            .padding()
        }
    }
}
