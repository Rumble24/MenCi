//
//  Date+SLAdd.swift
//  StarLive
//
//  Created by 王立朋 on 2021/3/15.
//

import Foundation

extension Date {
    static func millisecondsToHoursMinutesSecondsString (milliseconds : Int) -> (String) {
        let (h, m, s) = millisecondsToHoursMinutesSeconds(milliseconds: milliseconds)
        let hours: String = String(format: "%02ld", h)
        let minutes: String = String(format: "%02ld", m)
        let seconds: String = String(format: "%02ld", s)
        return "\(hours):\(minutes):\(seconds)"
    }
    
    static func millisecondsToHoursMinutesSeconds (milliseconds : Int) -> (Int, Int, Int) {
        return secondsToHoursMinutesSeconds(seconds: milliseconds / 1000)
    }
    
    static func secondsToHoursMinutesSeconds (seconds : Int) -> (Int, Int, Int) {
      return (seconds / 3600, (seconds % 3600) / 60, (seconds % 3600) % 60)
    }
    
    static func currentYearMonth () -> (Int, Int) {
        let now = Date()
        /// 使用公历 gregorian
        let calendar = Calendar(identifier: .gregorian)
        let year = calendar.component(.year, from: now)
        let month = calendar.component(.month, from: now)
        return (year, month)
    }
    
    static func fromFormatString (dateString: String, dateFormat: String = "yyyy-MM-dd HH:mm:ss") -> Date? {
        let formatter = DateFormatter.init()
        formatter.dateFormat = dateFormat
        return formatter.date(from: dateString)
    }
}
