import SwiftUI

// A custom button style to create the "Liquid Glass" effect
struct LiquidGlassButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(20)
            .background(
                ZStack {
                    // Create the glossy/sheen effect
                    AngularGradient(
                        gradient: Gradient(colors: [.white.opacity(0.4), .white.opacity(0.1)]),
                        center: .center,
                        startAngle: .degrees(0),
                        endAngle: .degrees(360)
                    )
                    .blur(radius: 5)

                    // The main glass material
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .blur(radius: 2)
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(.white.opacity(0.2), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 10)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(), value: configuration.isPressed)
    }
}


struct ContentView: View {
    @StateObject private var viewModel = TimerViewModel()
    @State private var animateGradient = false
    @State private var newTaskTitle: String = ""

    var body: some View {
        ZStack {
            // Animated background gradient for the "liquid" feel
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.blue.opacity(0.6),
                    Color.purple.opacity(0.6),
                    Color.pink.opacity(0.6)
                ]),
                startPoint: animateGradient ? .topLeading : .bottomLeading,
                endPoint: animateGradient ? .bottomTrailing : .topTrailing
            )
            .ignoresSafeArea()
            .onAppear {
                withAnimation(.linear(duration: 8.0).repeatForever(autoreverses: true)) {
                    animateGradient.toggle()
                }
            }

            // Main content view with a glass material background
            VStack(spacing: 20) {

                // Header
                Text(viewModel.sessionType.rawValue)
                    .font(.largeTitle)
                    .fontWeight(.heavy)
                    .foregroundColor(.primary.opacity(0.8))
                    .shadow(radius: 5)
                    .id("SessionType_\(viewModel.sessionType.rawValue)") // ID for transition
                    .transition(.opacity.combined(with: .scale))

                // Timer Display
                Text(formatTime(viewModel.timeRemaining))
                    .font(.system(size: 80, weight: .bold, design: .monospaced))
                    .foregroundColor(.primary.opacity(0.9))
                    .shadow(radius: 5)

                // Session Counter
                Text("Sessions complétées : \(viewModel.workSessionsCompleted)")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary.opacity(0.7))
                    .shadow(radius: 2)

                // Controls
                HStack(spacing: 20) {
                    // Start/Pause Button
                    Button(action: {
                        withAnimation(.spring()) {
                           viewModel.isActive ? viewModel.pauseTimer() : viewModel.startTimer()
                        }
                    }) {
                        Image(systemName: viewModel.isActive ? "pause.fill" : "play.fill")
                            .font(.title)
                    }
                    .buttonStyle(LiquidGlassButtonStyle())

                    // Reset Button
                    Button(action: {
                        withAnimation(.spring()) {
                            viewModel.resetTimer()
                        }
                    }) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.title)
                    }
                    .buttonStyle(LiquidGlassButtonStyle())

                    // Skip Button
                    Button(action: {
                         withAnimation(.spring()) {
                            viewModel.skipSession()
                         }
                    }) {
                        Image(systemName: "forward.fill")
                             .font(.title)
                    }
                    .buttonStyle(LiquidGlassButtonStyle())
                }
                .padding()

                // Task List
                List {
                    ForEach(viewModel.tasks) { task in
                        HStack {
                            Image(systemName: task.isCompleted ? "checkmark.square.fill" : "square")
                                .foregroundColor(task.isCompleted ? .green : .primary.opacity(0.7))
                            Text(task.title)
                                .strikethrough(task.isCompleted, color: .primary.opacity(0.5))
                                .foregroundColor(.primary.opacity(0.8))
                            Spacer()
                        }
                        .padding(.vertical, 5)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            withAnimation {
                                viewModel.toggleTaskCompletion(task: task)
                            }
                        }
                    }
                    .listRowBackground(Color.clear)
                }
                .listStyle(.plain)
                .background(Color.clear)
                .frame(height: 150) // Limit height to prevent taking over the screen

                // Add Task Input
                HStack {
                    TextField("Nouvelle tâche...", text: $newTaskTitle)
                        .textFieldStyle(.plain)
                        .padding(10)
                        .background(.thinMaterial)
                        .cornerRadius(10)

                    Button(action: {
                        withAnimation {
                            viewModel.addTask(title: newTaskTitle)
                            newTaskTitle = ""
                        }
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                    .disabled(newTaskTitle.isEmpty)
                }
            }
            .padding(30)
            .background(.ultraThinMaterial)
            .cornerRadius(30)
            .shadow(color: .black.opacity(0.3), radius: 20)
            .padding()
        }
        // Animate changes when the session type changes
        .animation(.spring(response: 0.5, dampingFraction: 0.6), value: viewModel.sessionType)
    }

    private func formatTime(_ timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
