import SwiftUI
import FamilyControls

struct ContentView: View {
    @EnvironmentObject var screenTimeManager: ScreenTimeManager
    
    var body: some View {
        NavigationView {
            List {
                if !screenTimeManager.isAuthorized {
                    AuthorizationView()
                        .listRowInsets(EdgeInsets())
                } else {
                    Section {
                        NavigationLink(destination: AppSelectionView()) {
                            HStack {
                                Image(systemName: "app.badge")
                                Text("Select Apps")
                                Spacer()
                                if !screenTimeManager.selectedApps.isEmpty {
                                    Text("\(screenTimeManager.selectedApps.count) selected")
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    } header: {
                        Text("Apps")
                    }
                    
                    Section {
                        NavigationLink(destination: TimeLimitView()) {
                            HStack {
                                Image(systemName: "clock")
                                Text("Time Limit Per Hour")
                                Spacer()
                                Text(formatTimeInterval(screenTimeManager.timeLimitPerHour))
                                    .foregroundColor(.secondary)
                            }
                        }
                    } header: {
                        Text("Limits")
                    }
                    
                    Section {
                        ForEach(screenTimeManager.schedules) { schedule in
                            NavigationLink(destination: ScheduleEditView(schedule: schedule)) {
                                ScheduleRowView(schedule: schedule)
                            }
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                screenTimeManager.removeSchedule(at: index)
                            }
                        }
                        
                        NavigationLink(destination: ScheduleEditView()) {
                            HStack {
                                Image(systemName: "plus.circle")
                                Text("Add Schedule")
                            }
                        }
                    } header: {
                        Text("Schedule")
                    } footer: {
                        Text("Set when the time limits should be active")
                    }
                    
                    Section {
                        Button(action: {
                            screenTimeManager.applySettings()
                        }) {
                            HStack {
                                Spacer()
                                Text("Apply Settings")
                                    .fontWeight(.semibold)
                                Spacer()
                            }
                        }
                        
                        Button(role: .destructive, action: {
                            screenTimeManager.clearAllSettings()
                        }) {
                            HStack {
                                Spacer()
                                Text("Clear All")
                                Spacer()
                            }
                        }
                    }
                }
            }
            .navigationTitle("Focus")
        }
    }
    
    private func formatTimeInterval(_ interval: TimeInterval) -> String {
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        
        if minutes > 0 && seconds > 0 {
            return "\(minutes)m \(seconds)s"
        } else if minutes > 0 {
            return "\(minutes) min"
        } else {
            return "\(seconds) sec"
        }
    }
}

struct AuthorizationView: View {
    @EnvironmentObject var screenTimeManager: ScreenTimeManager
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "lock.shield")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            Text("Screen Time Authorization Required")
                .font(.headline)
                .multilineTextAlignment(.center)
            
            Text("This app requires Screen Time permissions to limit app usage. Please authorize in Settings.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: {
                screenTimeManager.requestAuthorization()
            }) {
                Text("Request Authorization")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(10)
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 40)
    }
}

