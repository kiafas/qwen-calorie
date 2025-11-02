import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var settingsManager: SettingsManager
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Daily Goals")) {
                    HStack {
                        Text("Calories")
                        Spacer()
                        TextField("Calories", value: $settingsManager.dailyCalorieGoal, formatter: NumberFormatter())
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .frame(width: 100)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text("Protein (g)")
                        Spacer()
                        TextField("Protein", value: $settingsManager.dailyProteinGoal, formatter: NumberFormatter())
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .frame(width: 100)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text("Carbs (g)")
                        Spacer()
                        TextField("Carbs", value: $settingsManager.dailyCarbGoal, formatter: NumberFormatter())
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .frame(width: 100)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text("Fat (g)")
                        Spacer()
                        TextField("Fat", value: $settingsManager.dailyFatGoal, formatter: NumberFormatter())
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .frame(width: 100)
                            .multilineTextAlignment(.trailing)
                    }
                }
                
                Section(header: Text("Preferences")) {
                    Picker("Unit System", selection: $settingsManager.unitSystem) {
                        Text("Metric").tag(UnitSystem.metric)
                        Text("Imperial").tag(UnitSystem.imperial)
                    }
                    
                    Toggle("Show Macros", isOn: $settingsManager.showMacros)
                    
                    VStack(alignment: .leading) {
                        Text("Start Day At")
                        Text("Hour when the day starts (e.g. 5 AM)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Stepper("Start at \(settingsManager.startDayAt) AM", value: $settingsManager.startDayAt, in: 0...12)
                        Spacer()
                        Text("\(settingsManager.startDayAt) AM")
                    }
                }
                
                Section(header: Text("App Information")) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Version")
                            Spacer()
                            Text("1.0.0")
                                .foregroundColor(.secondary)
                        }
                        
                        HStack {
                            Text("Developer")
                            Spacer()
                            Text("Your Name")
                                .foregroundColor(.secondary)
                        }
                        
                        Button("Rate this App") {
                            // In a real app, open App Store
                            print("Rate the app tapped")
                        }
                        
                        Button("Send Feedback") {
                            // In a real app, open mail
                            print("Send feedback tapped")
                        }
                    }
                }
                
                Section {
                    Button("Reset All Data") {
                        // In a real app, implement data reset
                        print("Reset data tapped")
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationTitle("Settings")
        }
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
            .environmentObject(SettingsManager())
    }
}