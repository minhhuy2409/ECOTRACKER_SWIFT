import SwiftUI

struct HabitsView: View {
    @State private var viewModel = HabitViewModel()
    @State private var showCustomHabitSheet = false
    @State private var newHabitTitle = ""
    @State private var newHabitSaving = "1.5"
    @State private var selectedCategory: HabitCategory = .transport
    
    var body: some View {
        ZStack {
            Color.ecoCream.opacity(0.4).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header & Metrics card
                VStack(spacing: 16) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Habits Tracker")
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundStyle(Color.ecoText)
                            Text("Form small habits to save the planet")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    
                    metricsSummaryCard
                }
                .padding(.top, 10)
                .padding(.bottom, 16)
                
                // Filters & Search
                VStack(spacing: 12) {
                    SearchBar(text: $viewModel.searchQuery)
                        .padding(.horizontal, 16)
                    
                    categoryFilterRow
                }
                .padding(.bottom, 14)
                
                // Habit List
                ScrollView(showsIndicators: false) {
                    if viewModel.isLoading {
                        ProgressView()
                            .padding(.top, 40)
                    } else if viewModel.filteredHabits.isEmpty {
                        emptyStateView
                    } else {
                        VStack(spacing: 10) {
                            ForEach(viewModel.filteredHabits) { habit in
                                HabitTile(habit: habit) {
                                    Task {
                                        await viewModel.toggleHabit(habit)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    
                    Spacer().frame(height: 30)
                }
                
                // Floating Action Button
                GlassButton(title: "Add Custom Habit", iconName: "plus.circle.fill") {
                    showCustomHabitSheet = true
                }
                .padding(.bottom, 16)
            }
        }
        .task {
            await viewModel.loadHabits()
        }
        .sheet(isPresented: $showCustomHabitSheet) {
            customHabitSheet
        }
    }
    
    private var metricsSummaryCard: some View {
        EcoCard(cornerRadius: 24) {
            HStack(spacing: 16) {
                ProgressRing(progress: viewModel.completionProgress, size: 76, strokeWidth: 10)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Daily Progress")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.secondary)
                    
                    let completed = viewModel.habits.filter { $0.isCompletedToday }.count
                    Text("\(completed) of \(viewModel.habits.count) Done")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.ecoText)
                    
                    Text("Saved \(viewModel.totalCo2SavedToday.formatted(.number.precision(.fractionLength(1)))) kg CO2 so far today")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Color.ecoPrimaryGreen)
                }
                Spacer()
            }
        }
        .padding(.horizontal, 16)
    }
    
    private var categoryFilterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                // "All" Pill
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        viewModel.selectedCategory = nil
                    }
                }) {
                    Text("All")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(viewModel.selectedCategory == nil ? .white : Color.ecoText)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(viewModel.selectedCategory == nil ? Color.ecoPrimaryGreen : Color.white.opacity(0.8))
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                
                ForEach(HabitCategory.allCases) { cat in
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            viewModel.selectedCategory = cat
                        }
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: cat.iconName)
                            Text(cat.rawValue)
                        }
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(viewModel.selectedCategory == cat ? .white : Color.ecoText)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(viewModel.selectedCategory == cat ? Color.ecoPrimaryGreen : Color.white.opacity(0.8))
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "magnifyingglass.circle")
                .font(.system(size: 54))
                .foregroundStyle(.secondary.opacity(0.6))
                .padding(.top, 40)
            
            Text("No Habits Found")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(.secondary)
            
            Text("Try clearing searches or filters.")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
        }
    }
    
    private var customHabitSheet: some View {
        NavigationStack {
            Form {
                Section("Habit Details") {
                    TextField("Habit Title (e.g., Turn off Lights)", text: $newHabitTitle)
                    
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(HabitCategory.allCases) { cat in
                            Text(cat.rawValue).tag(cat)
                        }
                    }
                }
                
                Section("Environmental Impact") {
                    HStack {
                        Text("Carbon Saved (kg CO2)")
                        Spacer()
                        TextField("1.5", text: $newHabitSaving)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                }
            }
            .navigationTitle("Add Custom Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showCustomHabitSheet = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let saving = Double(newHabitSaving) ?? 1.5
                        let newHabit = Habit(
                            id: UUID().uuidString,
                            title: newHabitTitle,
                            description: "Custom tracked eco habit",
                            category: selectedCategory,
                            carbonSaving: saving,
                            xpReward: 30,
                            isCompletedToday: false,
                            completedCount: 0
                        )
                        viewModel.habits.append(newHabit)
                        showCustomHabitSheet = false
                        newHabitTitle = ""
                    }
                    .disabled(newHabitTitle.isEmpty)
                }
            }
        }
    }
}

struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            
            TextField("Search habits...", text: $text)
                .font(.system(size: 14))
            
            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(10)
        .background(Color.white.opacity(0.8))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    HabitsView()
}
