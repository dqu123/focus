import SwiftUI

struct ScheduleEditView: View {
    @EnvironmentObject var screenTimeManager: ScreenTimeManager
    @Environment(\.dismiss) var dismiss
    
    let schedule: Schedule?
    
    @State private var startTime: Date
    @State private var endTime: Date
    @State private var selectedDays: Set<Int>
    
    @State private var isNewSchedule: Bool
    
    init(schedule: Schedule? = nil) {
        self.schedule = schedule
        if let schedule = schedule {
            _startTime = State(initialValue: schedule.startTime)
            _endTime = State(initialValue: schedule.endTime)
            _selectedDays = State(initialValue: schedule.daysOfWeek)
            _isNewSchedule = State(initialValue: false)
        } else {
            let calendar = Calendar.current
            let now = Date()
            let components = calendar.dateComponents([.year, .month, .day], from: now)
            
            var start = calendar.date(from: components)!
            start = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: start)!
            
            var end = calendar.date(from: components)!
            end = calendar.date(bySettingHour: 17, minute: 0, second: 0, of: end)!
            
            _startTime = State(initialValue: start)
            _endTime = State(initialValue: end)
            _selectedDays = State(initialValue: Set([2, 3, 4, 5, 6])) // Monday-Friday
            _isNewSchedule = State(initialValue: true)
        }
    }
    
    private let daysOfWeek = [
        (1, "Sunday"),
        (2, "Monday"),
        (3, "Tuesday"),
        (4, "Wednesday"),
        (5, "Thursday"),
        (6, "Friday"),
        (7, "Saturday")
    ]
    
    var body: some View {
        Form {
            Section {
                DatePicker("Start Time", selection: $startTime, displayedComponents: .hourAndMinute)
                DatePicker("End Time", selection: $endTime, displayedComponents: .hourAndMinute)
            } header: {
                Text("Time Range")
            } footer: {
                if endTime <= startTime {
                    Text("End time must be after start time")
                        .foregroundColor(.red)
                }
            }
            
            Section {
                ForEach(daysOfWeek, id: \.0) { day, name in
                    Button(action: {
                        if selectedDays.contains(day) {
                            selectedDays.remove(day)
                        } else {
                            selectedDays.insert(day)
                        }
                    }) {
                        HStack {
                            Text(name)
                            Spacer()
                            if selectedDays.contains(day) {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                    .foregroundColor(.primary)
                }
            } header: {
                Text("Days of Week")
            }
            
            Section {
                if !isNewSchedule, let schedule = schedule {
                    if let index = screenTimeManager.schedules.firstIndex(where: { $0.id == schedule.id }) {
                        Button(role: .destructive, action: {
                            screenTimeManager.removeSchedule(at: index)
                            dismiss()
                        }) {
                            HStack {
                                Spacer()
                                Text("Delete Schedule")
                                Spacer()
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(isNewSchedule ? "New Schedule" : "Edit Schedule")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save") {
                    saveSchedule()
                }
                .disabled(endTime <= startTime || selectedDays.isEmpty)
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel") {
                    dismiss()
                }
            }
        }
    }
    
    private func saveSchedule() {
        let newSchedule = Schedule(
            id: schedule?.id ?? UUID(),
            startTime: startTime,
            endTime: endTime,
            daysOfWeek: selectedDays
        )
        
        if let existingSchedule = schedule,
           let index = screenTimeManager.schedules.firstIndex(where: { $0.id == existingSchedule.id }) {
            screenTimeManager.updateSchedule(at: index, with: newSchedule)
        } else {
            screenTimeManager.addSchedule(newSchedule)
        }
        
        dismiss()
    }
}

struct ScheduleRowView: View {
    let schedule: Schedule
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(formatDays(schedule.daysOfWeek))
                    .font(.headline)
                Spacer()
                if schedule.isActive {
                    Text("Active")
                        .font(.caption)
                        .foregroundColor(.green)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.green.opacity(0.2))
                        .cornerRadius(4)
                }
            }
            
            Text(formatTimeRange(schedule.startTime, schedule.endTime))
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
    
    private func formatDays(_ days: Set<Int>) -> String {
        let dayNames = [
            1: "Sun", 2: "Mon", 3: "Tue", 4: "Wed",
            5: "Thu", 6: "Fri", 7: "Sat"
        ]
        
        let sortedDays = days.sorted()
        if sortedDays == [2, 3, 4, 5, 6] {
            return "Weekdays"
        } else if sortedDays == [1, 7] {
            return "Weekends"
        } else if sortedDays.count == 7 {
            return "Every Day"
        } else {
            return sortedDays.compactMap { dayNames[$0] }.joined(separator: ", ")
        }
    }
    
    private func formatTimeRange(_ start: Date, _ end: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        
        return "\(formatter.string(from: start)) - \(formatter.string(from: end))"
    }
}

