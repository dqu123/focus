import SwiftUI

struct TimeLimitView: View {
    @EnvironmentObject var screenTimeManager: ScreenTimeManager
    @State private var minutes: Int = 1
    @State private var seconds: Int = 0
    
    var body: some View {
        Form {
            Section {
                VStack(spacing: 20) {
                    HStack {
                        Text("Minutes")
                            .font(.headline)
                        Spacer()
                        Picker("Minutes", selection: $minutes) {
                            ForEach(0..<60) { minute in
                                Text("\(minute)").tag(minute)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(width: 100)
                    }
                    
                    HStack {
                        Text("Seconds")
                            .font(.headline)
                        Spacer()
                        Picker("Seconds", selection: $seconds) {
                            ForEach(0..<60) { second in
                                Text("\(second)").tag(second)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(width: 100)
                    }
                }
                .padding(.vertical)
            } header: {
                Text("Time Limit Per Hour")
            } footer: {
                Text("During the scheduled periods, selected apps will be limited to this amount of time per hour.")
            }
            
            Section {
                HStack {
                    Text("Current Setting:")
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(formatTimeLimit(minutes: minutes, seconds: seconds))
                        .fontWeight(.semibold)
                }
            }
        }
        .navigationTitle("Time Limit")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            let totalSeconds = Int(screenTimeManager.timeLimitPerHour)
            minutes = totalSeconds / 60
            seconds = totalSeconds % 60
        }
        .onChange(of: minutes) { _ in
            updateTimeLimit()
        }
        .onChange(of: seconds) { _ in
            updateTimeLimit()
        }
    }
    
    private func updateTimeLimit() {
        let totalSeconds = TimeInterval(minutes * 60 + seconds)
        screenTimeManager.setTimeLimit(totalSeconds)
    }
    
    private func formatTimeLimit(minutes: Int, seconds: Int) -> String {
        if minutes > 0 && seconds > 0 {
            return "\(minutes)m \(seconds)s"
        } else if minutes > 0 {
            return "\(minutes) minute\(minutes == 1 ? "" : "s")"
        } else {
            return "\(seconds) second\(seconds == 1 ? "" : "s")"
        }
    }
}

