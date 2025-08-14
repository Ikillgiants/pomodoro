import Foundation
import Combine
import AVFoundation

class TimerViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var sessionType: SessionType = .work
    @Published var timeRemaining: TimeInterval
    @Published var isActive: Bool = false
    @Published var workSessionsCompleted: Int = 0
    @Published var tasks: [Task] = []

    // MARK: - Private Properties
    private var timer: AnyCancellable?
    private var longBreakInterval = 4
    private var audioPlayer: AVAudioPlayer?

    // MARK: - Initialization
    init() {
        self.timeRemaining = sessionType.duration
    }

    // MARK: - Timer Controls
    func startTimer() {
        guard !isActive else { return }
        isActive = true

        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }

                if self.timeRemaining > 0 {
                    self.timeRemaining -= 1
                } else {
                    self.sessionDidFinish()
                }
            }
    }

    func pauseTimer() {
        isActive = false
        timer?.cancel()
    }

    func resetTimer() {
        pauseTimer()
        timeRemaining = sessionType.duration
    }

    func skipSession() {
        sessionDidFinish()
    }

    // MARK: - Private Helpers
    private func sessionDidFinish() {
        playSound()
        pauseTimer()

        if sessionType == .work {
            workSessionsCompleted += 1
        }

        // Determine next session
        if workSessionsCompleted > 0 && workSessionsCompleted % longBreakInterval == 0 {
            sessionType = .longBreak
        } else if sessionType == .work {
            sessionType = .shortBreak
        } else {
            sessionType = .work
        }

        // Reset for the new session
        timeRemaining = sessionType.duration
    }

    private func playSound() {
        guard let soundURL = Bundle.main.url(forResource: "alert", withExtension: "mp3") else {
            print("Could not find sound file.")
            return
        }

        do {
            audioPlayer = try AVAudioPlayer(contentsOf: soundURL)
            audioPlayer?.play()
        } catch {
            print("Could not play sound file: \(error.localizedDescription)")
        }
    }

    // MARK: - Task Management
    func addTask(title: String) {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedTitle.isEmpty {
            let newTask = Task(title: trimmedTitle)
            tasks.append(newTask)
        }
    }

    func toggleTaskCompletion(task: Task) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index].isCompleted.toggle()
        }
    }
}
