import Foundation
import FamilyControls
import ManagedSettings
import SwiftUI

class ScreenTimeManager: ObservableObject {
    @Published var selectedApps: Set<ApplicationToken> = []
    @Published var timeLimitPerHour: TimeInterval = 60 // Default: 1 minute in seconds
    @Published var schedules: [Schedule] = []
    @Published var isAuthorized = false
    
    private let authorizationCenter = AuthorizationCenter.shared
    private let store = ManagedSettingsStore()
    
    init() {
        checkAuthorization()
    }
    
    func requestAuthorization() {
        Task {
            do {
                try await authorizationCenter.requestAuthorization(for: .individual)
                await MainActor.run {
                    isAuthorized = true
                }
            } catch {
                print("Authorization failed: \(error)")
            }
        }
    }
    
    func checkAuthorization() {
        isAuthorized = authorizationCenter.authorizationStatus == .approved
    }
    
    func setTimeLimit(_ limit: TimeInterval) {
        timeLimitPerHour = limit
        applySettings()
    }
    
    func addSchedule(_ schedule: Schedule) {
        schedules.append(schedule)
        applySettings()
    }
    
    func removeSchedule(at index: Int) {
        schedules.remove(at: index)
        applySettings()
    }
    
    func updateSchedule(at index: Int, with schedule: Schedule) {
        schedules[index] = schedule
        applySettings()
    }
    
    func applySettings() {
        guard isAuthorized else { return }
        
        // Clear previous settings
        store.clearAllSettings()
        
        // Set application block
        if !selectedApps.isEmpty {
            let tokens = Array(selectedApps)
            store.application.blockedApplications = Set(tokens)
        }
        
        // Set time limits and schedules
        configureTimeLimits()
    }
    
    private func configureTimeLimits() {
        // Note: iOS Screen Time API doesn't directly support per-hour limits
        // We'll use application blocking during scheduled times as a workaround
        // For true per-hour limits, we'd need to use MDM or enterprise solutions
        
        // Clear any existing shields
        store.shield.applications = Set(selectedApps)
        
        // In a production app, you would use a background task or notification
        // to check time limits and apply/remove blocks accordingly
    }
    
    func clearAllSettings() {
        store.clearAllSettings()
        selectedApps.removeAll()
        schedules.removeAll()
    }
}

