//
//  SettingsView.swift
//  Daily APOD
//
//  Created by Thomas Wolfis on 14/08/2026.
//

import SwiftUI

struct SettingsView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        @Bindable var appState = appState
        
        NavigationStack {
            Form {
                Section {
                    Toggle("Retrieve HD URL", isOn: $appState.useHD)
                } footer: {
                    Text("When enabled, the app will fetch high-definition images. This may use more bandwidth.")
                        .font(.caption)
                }
            }
            .formStyle(.grouped)
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    SettingsView()
        .environment(AppState())
}
