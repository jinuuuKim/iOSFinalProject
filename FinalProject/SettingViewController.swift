//
//  ViewController.swift
//  FinalProject
//
//  Created by 김진우 on 5/26/25.
//

import UIKit
import SafariServices

class SettingViewController: UIViewController {
        
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var notificationSwitch: UISwitch!
    @IBOutlet weak var datePicker: UIDatePicker!
    @IBOutlet weak var timeLabel: UILabel!
    @IBOutlet weak var topView: UIView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        topView.backgroundColor = UIColor(red: 66/255, green: 117/255, blue: 245/255, alpha: 1.0)
        cardView.layer.cornerRadius = 16
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = UIColor.lightGray.cgColor
        cardView.backgroundColor = UIColor(red: 229/255, green: 234/255, blue: 240/255, alpha: 1.0)
        cardView.layer.masksToBounds = true

        if UserDefaults.standard.object(forKey: "notificationEnabled") == nil {
            UserDefaults.standard.set(true, forKey: "notificationEnabled")
        }
        let savedState = UserDefaults.standard.bool(forKey: "notificationEnabled")
        notificationSwitch.isOn = savedState
        datePicker.isEnabled = savedState

        let formatter = DateFormatter()
        formatter.dateFormat = "a h시 m분"
        formatter.locale = Locale(identifier: "ko_KR")

        if UserDefaults.standard.object(forKey: "notificationHour") == nil ||
            UserDefaults.standard.object(forKey: "notificationMinute") == nil {

            let now = Date()
            let calendar = Calendar.current
            let hour = calendar.component(.hour, from: now)
            let minute = calendar.component(.minute, from: now)

            UserDefaults.standard.set(hour, forKey: "notificationHour")
            UserDefaults.standard.set(minute, forKey: "notificationMinute")

            datePicker.date = now
            timeLabel.text = formatter.string(from: now)

            if savedState {
                scheduleNotification()
            }

        } else {
            if let hour = UserDefaults.standard.value(forKey: "notificationHour") as? Int,
               let minute = UserDefaults.standard.value(forKey: "notificationMinute") as? Int {
                var components = DateComponents()
                components.hour = hour
                components.minute = minute
                if let date = Calendar.current.date(from: components) {
                    datePicker.date = date
                    timeLabel.text = formatter.string(from: date)
                }
            }
        }
        if savedState {
            scheduleNotification()
        }
    }

    @IBAction func notificationSwitchChanged(_ sender: UISwitch) {
        UserDefaults.standard.set(sender.isOn, forKey: "notificationEnabled")
        datePicker.isEnabled = sender.isOn

        if sender.isOn {
            scheduleNotification()
        } else {
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["dailyNews"])
            print("❌ 알림 취소됨")
        }
    }
    
    @IBAction func dateChanged(_ sender: UIDatePicker) {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: sender.date)

        let hour = components.hour ?? 0
        let minute = components.minute ?? 0
        UserDefaults.standard.set(hour, forKey: "notificationHour")
        UserDefaults.standard.set(minute, forKey: "notificationMinute")

        let formatter = DateFormatter()
        formatter.dateFormat = "a h시 m분"
        formatter.locale = Locale(identifier: "ko_KR")
        timeLabel.text = formatter.string(from: sender.date)
        
        let isNotificationEnabled = UserDefaults.standard.bool(forKey: "notificationEnabled")
        if isNotificationEnabled {
                scheduleNotification()
        }
    }
    
    func scheduleNotification() {
        let hour = UserDefaults.standard.integer(forKey: "notificationHour")
        let minute = UserDefaults.standard.integer(forKey: "notificationMinute")
        
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)

        let content = UNMutableNotificationContent()
        content.title = "TODAY NEWS"
        content.body = "오늘의 뉴스를 확인해보세요."
        content.sound = .default

        let request = UNNotificationRequest(identifier: "dailyNews", content: content, trigger: trigger)
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["dailyNews"])
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("❌ 알림 예약 실패: \(error)")
            } else {
                print("✅ 알림 예약됨: \(hour):\(minute)")
            }
        }
    }
}

