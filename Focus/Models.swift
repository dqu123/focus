import Foundation

struct Schedule: Identifiable, Codable {
    let id: UUID
    var startTime: Date
    var endTime: Date
    var daysOfWeek: Set<Int> // 1 = Sunday, 2 = Monday, ..., 7 = Saturday
    
    init(id: UUID = UUID(), startTime: Date, endTime: Date, daysOfWeek: Set<Int>) {
        self.id = id
        self.startTime = startTime
        self.endTime = endTime
        self.daysOfWeek = daysOfWeek
    }
    
    var isActive: Bool {
        let calendar = Calendar.current
        let now = Date()
        let currentDay = calendar.component(.weekday, from: now)
        
        guard daysOfWeek.contains(currentDay) else { return false }
        
        let currentTime = calendar.dateComponents([.hour, .minute], from: now)
        let startTimeComponents = calendar.dateComponents([.hour, .minute], from: startTime)
        let endTimeComponents = calendar.dateComponents([.hour, .minute], from: endTime)
        
        let currentMinutes = currentTime.hour! * 60 + currentTime.minute!
        let startMinutes = startTimeComponents.hour! * 60 + startTimeComponents.minute!
        let endMinutes = endTimeComponents.hour! * 60 + endTimeComponents.minute!
        
        return currentMinutes >= startMinutes && currentMinutes <= endMinutes
    }
}

