//
//  Settings.swift
//  PetFinder
//
//  Created by Bruno Gabriel Ferreira Santos on 19/01/2026.
//

import SwiftUI

struct SettingsView: View {
    @AppStorage("cache_ttl_seconds") private var cacheTTLSeconds: Int = 3600 // default 1h
    @AppStorage("notifications_enabled") private var notificationsEnabled: Bool = false
    @State private var notificationsSystemAuthorized: Bool = false
    @State private var showNotifDeniedAlert: Bool = false

    @State private var selectedPreset: CachePreset = .h1

    enum CachePreset: String, CaseIterable, Identifiable {
        case min15 = "15m"
        case min30 = "30m"
        case h1 = "1h"
        case h6 = "6h"
        case h12 = "12h"
        case h24 = "24h"

        var id: String { rawValue }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Cache") {
                    // Presets
                    Picker("Duração", selection: $selectedPreset) {
                        ForEach(CachePreset.allCases, id: \.id) { preset in
                            Text(preset.rawValue).tag(preset)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: selectedPreset) { oldValue, newValue in
                        let minutes = presetToMinutes(newValue)
                        cacheTTLSeconds = minutes * 60
                    }

                    Text("Depois deste período, os dados são atualizados na próxima utilização.")
                        .font(.footnote)
                        .foregroundColor(.secondary)

                    Text("Atual: \(humanizeMinutes(presetToMinutes(selectedPreset)))")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }

                Section("Notificações") {
                    Toggle("Permitir notificações", isOn: notificationsBinding)
                        .alert("Permissão negada", isPresented: $showNotifDeniedAlert) {
                            Button("Abrir Definições") {
                                if let url = URL(string: UIApplication.openSettingsURLString) {
                                    UIApplication.shared.open(url)
                                }
                            }
                            Button("OK", role: .cancel) {}
                        } message: {
                            Text("Para ativar notificações, permita nas Definições do sistema.")
                        }

                    Button("Notificação aleatória agora") {
                        Task { await NotificationService.shared.sendRandomPetNow() }
                    }
                    .disabled(!notificationsSystemAuthorized || !notificationsEnabled)

                    Toggle("Notificação diária", isOn: dailyNotifBinding)
                        .disabled(!notificationsSystemAuthorized || !notificationsEnabled)
                }
            }
            .navigationTitle("Definições")
            .onAppear {
                // Sync preset with stored value (choose nearest)
                let seconds = cacheTTLSeconds > 0 ? cacheTTLSeconds : 3600
                let minutes = Int(Double(seconds) / 60.0)
                selectedPreset = minutesToNearestPreset(minutes)
                Task { notificationsSystemAuthorized = await NotificationService.shared.isAuthorized() }
            }
        }
    }

    // MARK: - Daily Notification Toggle Binding
    @AppStorage("daily_notif_enabled") private var dailyNotifEnabled: Bool = false
    private var dailyNotifBinding: Binding<Bool> {
        Binding(get: { dailyNotifEnabled }, set: { newValue in
            dailyNotifEnabled = newValue
            if newValue {
                Task { await NotificationService.shared.scheduleDailyRandomPets() }
            } else {
                Task { await NotificationService.shared.cancelDailyRandomPets() }
            }
        })
    }

    // MARK: - Notifications Permission Toggle Binding
    private var notificationsBinding: Binding<Bool> {
        Binding(get: { notificationsEnabled }, set: { newValue in
            notificationsEnabled = newValue
            if newValue {
                Task {
                    let authorized = await NotificationService.shared.isAuthorized()
                    await MainActor.run {
                        notificationsSystemAuthorized = authorized
                        if !authorized {
                            showNotifDeniedAlert = true
                            notificationsEnabled = false
                        } else {
                            notificationsEnabled = true
                        }
                    }
                }
            } else {
                // Se notificações forem desligadas, também desligar notificação diária
                dailyNotifEnabled = false
                // Forçar atualização visual do toggle
                DispatchQueue.main.async {
                    dailyNotifEnabled = false
                }
                Task { await NotificationService.shared.cancelDailyRandomPets() }
            }
        })
    }

    private func humanizeMinutes(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes) min" }
        let hours = Double(minutes) / 60.0
        if hours.truncatingRemainder(dividingBy: 1) == 0 {
            return "\(Int(hours)) h"
        } else {
            return String(format: "%.1f h", hours)
        }
    }

    private func presetToMinutes(_ preset: CachePreset) -> Int {
        switch preset {
        case .min15: return 15
        case .min30: return 30
        case .h1: return 60
        case .h6: return 360
        case .h12: return 720
        case .h24: return 1440
        }
    }

    private func minutesToNearestPreset(_ minutes: Int) -> CachePreset {
        let options: [(CachePreset, Int)] = [
            (.min15, 15), (.min30, 30), (.h1, 60), (.h6, 360), (.h12, 720), (.h24, 1440)
        ]
        let nearest = options.min { abs($0.1 - minutes) < abs($1.1 - minutes) }?.0
        return nearest ?? .h1
    }
}
