import SwiftUI
import FamilyControls

struct AppSelectionView: View {
    @EnvironmentObject var screenTimeManager: ScreenTimeManager
    @State private var showPicker = false
    
    var body: some View {
        VStack(spacing: 20) {
            if screenTimeManager.selectedApps.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "app.badge")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                    
                    Text("No Apps Selected")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    Text("Tap the button below to select apps to limit")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    Section {
                        ForEach(Array(screenTimeManager.selectedApps), id: \.hashValue) { token in
                            HStack {
                                Image(systemName: "app.fill")
                                Text("Selected App")
                                    .font(.body)
                            }
                        }
                    } header: {
                        Text("Selected Apps (\(screenTimeManager.selectedApps.count))")
                    }
                }
            }
            
            Button(action: {
                showPicker = true
            }) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text(screenTimeManager.selectedApps.isEmpty ? "Select Apps" : "Change Selection")
                }
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .cornerRadius(10)
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
        .navigationTitle("Select Apps")
        .familyActivityPicker(isPresented: $showPicker, selection: Binding(
            get: { screenTimeManager.selectedApps },
            set: { screenTimeManager.selectedApps = $0 }
        ))
        .onChange(of: screenTimeManager.selectedApps) { _ in
            screenTimeManager.applySettings()
        }
    }
}

