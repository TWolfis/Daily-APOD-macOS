//
//  SettingsView.swift
//  Daily APOD
//
//  Created by Thomas Wolfis on 14/08/2026.
//

import SwiftUI

struct SettingsView: View {
    @Binding var apiKey: String
    @Binding var useHD: Bool
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("API Key", text: $apiKey)
                        .textFieldStyle(.plain)
                        .font(.system(.body, design: .monospaced))
                } header: {
                    Text("NASA API Key")
                } footer: {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Enter your NASA API key to access the APOD service.")
                        
                        Link("Get a free API key at api.nasa.gov", 
                             destination: URL(string: "https://api.nasa.gov")!)
                            .font(.caption)
                    }
                }
                Section {
                    Toggle("Retrieve HD URL", isOn: $useHD)
                } footer: {
                    Text("When enabled, the app will fetch high-definition images. This may use more bandwidth.")
                        .font(.caption)
                }
                Section {
                    Button("Reset to Demo Key") {
                        apiKey = "DEMO_KEY"
                    }
                    .foregroundStyle(.orange)
                } footer: {
                    Text("The demo key has limited requests. Get your own key for better experience.")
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
    SettingsView(apiKey: .constant("DEMO_KEY"), useHD: .constant(true))
}
