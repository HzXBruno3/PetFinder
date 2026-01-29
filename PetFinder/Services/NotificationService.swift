//
//  NotificationService.swift
//  PetFinder
//
//  Created by Bruno Gabriel Ferreira Santos on 20/01/2026.
//

import Foundation
import UserNotifications

final class NotificationService: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationService()
    private override init() {
        super.init()
    }

    /// Call once at app launch to enable foreground banners
    func configure() {
        UNUserNotificationCenter.current().delegate = self
    }

    @MainActor
    func requestAuthorization() async {
        let center = UNUserNotificationCenter.current()
        do {
            _ = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            // No automatic notifications on grant; user controls sending
        } catch {
            // Optionally handle error (e.g., show alert)
        }
    }

    func isAuthorized() async -> Bool {
        await withCheckedContinuation { continuation in
            UNUserNotificationCenter.current().getNotificationSettings { settings in
                let ok = settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional
                continuation.resume(returning: ok)
            }
        }
    }

    func sendRandomPetNow() async {
        guard await isAuthorized() else { return }
        do {
            let pets = try await PetService.shared.fetchPets()
            guard let pet = pets.randomElement() else { return }
            await scheduleNow(for: pet)
        } catch {
            // ignore errors
        }
    }

    func scheduleDailyRandomPets(hour: Int = 9, minute: Int = 0, days: Int = 7) async {
        guard await isAuthorized() else { return }
        // Clear previous scheduled daily notifications
        await cancelDailyRandomPets()
        do {
            let pets = try await PetService.shared.fetchPets()
            guard !pets.isEmpty else { return }
            let center = UNUserNotificationCenter.current()
            let calendar = Calendar.current
            let startDate = Date()
            for offset in 0..<days {
                let date = calendar.date(byAdding: .day, value: offset, to: startDate) ?? startDate
                var comps = calendar.dateComponents([.year, .month, .day], from: date)
                comps.hour = hour
                comps.minute = minute

                let identifier = "daily_random_pet_\(comps.year ?? 0)_\(comps.month ?? 0)_\(comps.day ?? 0)"
                let pet = pets.randomElement()!

                let content = makeContent(for: pet)
                let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
                let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
                try await center.add(request)
            }
        } catch {
            // ignore errors
        }
    }

    func cancelDailyRandomPets() async {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
    }

    private func scheduleNow(for pet: Pet) async {
        let content = makeContent(for: pet)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: "random_pet_now", content: content, trigger: trigger)
        // Ignore potential errors on immediate scheduling
        try? await UNUserNotificationCenter.current().add(request)
    }

    private func makeContent(for pet: Pet) -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = pet.petName
        content.subtitle = "\(pet.primaryBreed) • \(pet.age) • \(pet.sex)"
        content.body = "Em \(pet.addrCity), \(pet.addrStateCode)"
        content.sound = .default
        content.userInfo = ["pet_id": pet.id]
        return content
    }

    // Show banner/list/sound while app is in foreground
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }
}



