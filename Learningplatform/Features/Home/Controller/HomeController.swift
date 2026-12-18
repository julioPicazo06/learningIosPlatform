import SwiftUI
#if os(iOS)
import UIKit
#endif

struct BackClaim: Identifiable {
    let id = UUID()
    let action: () -> Void
}

nonisolated enum HomeRoute: Hashable, Sendable {
    case progress
    case avatars
}

struct HomeController: View {
    private static let splashDurationNanoseconds: UInt64 = 400_000_000

    @State private var modelView: HomeModelView
    @State private var progress: LearningProgress
    @State private var selectedCourseID: String
    @State private var path = NavigationPath()
    @State private var hidesCourseBar = false
    @State private var backClaims: [BackClaim] = []
    @State private var showsSplash = true
    @State private var didScheduleSplash = false

    init() {
        let progress = LearningProgress(snapshot: ProgressArchive.load())
        progress.onChange = { ProgressArchive.save($0) }
        let modelView = HomeModelView(progress: progress)
        _progress = State(initialValue: progress)
        _modelView = State(initialValue: modelView)
        _selectedCourseID = State(initialValue: modelView.rows.first?.id ?? "")
    }

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                if !hidesCourseBar {
                    CourseBar(
                        avatarAsset: modelView.avatarAssetName,
                        avatarSpecies: modelView.avatarSpecies,
                        name: selectedCourse?.name ?? "Curso",
                        action: openProgress,
                        onBack: backClaims.last?.action
                    )
                }
                NavigationStack(path: $path) {
                    Group {
                        if let course = selectedCourse {
                            CourseController(course: course, progress: progress)
                                .id(course.id)
                        }
                    }
                    .navigationDestination(for: HomeRoute.self) { route in
                        switch route {
                        case .progress:
                            StandingController(
                                progress: progress,
                                selectedCourseID: selectedCourseID,
                                onSelect: chooseCourse,
                                onChooseAvatar: openAvatars
                            )
                        case .avatars:
                            AvatarController(progress: progress)
                        }
                    }
                }
            }
            .opacity(showsSplash ? 0 : 1)

            if showsSplash {
                SplashView()
                    .transition(.identity)
                    .zIndex(1)
            }
        }
        .environment(\.appPalette, AppTheme.bosque)
        .environment(\.setCourseBarHidden) { hidesCourseBar = $0 }
        .environment(\.pushBack) { action in
            let claim = BackClaim(action: action)
            backClaims.append(claim)
            return claim.id
        }
        .environment(\.popBack) { id in
            backClaims.removeAll { $0.id == id }
        }
        .background {
            #if os(iOS)
            ThreeFingerTap(action: toggleExperience)
            #endif
        }
        .onAppear {
            guard !didScheduleSplash else { return }
            didScheduleSplash = true
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: Self.splashDurationNanoseconds)
                showsSplash = false
            }
        }
    }

    private func toggleExperience() {
        if let stashed = ProgressArchive.loadStash() {
            ProgressArchive.saveStash(nil)
            progress.replace(with: stashed)
        } else {
            ProgressArchive.saveStash(progress.snapshot())
            progress.resetExperience()
        }
    }

    private var selectedCourse: Course? {
        modelView.course(id: selectedCourseID)
    }

    private func openProgress() {
        path.append(HomeRoute.progress)
    }

    private func openAvatars() {
        path.append(HomeRoute.avatars)
    }

    private func chooseCourse(id: String) {
        guard modelView.course(id: id) != nil else { return }
        selectedCourseID = id
        path = NavigationPath()
    }
}

#if os(iOS)
private struct ThreeFingerTap: UIViewRepresentable {
    var action: () -> Void

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isUserInteractionEnabled = false
        context.coordinator.install(from: view)
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        context.coordinator.action = action
        context.coordinator.install(from: uiView)
    }

    static func dismantleUIView(_ uiView: UIView, coordinator: Coordinator) {
        coordinator.remove()
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(action: action)
    }

    final class Coordinator: NSObject {
        var action: () -> Void
        private var recognizer: UITapGestureRecognizer?
        private weak var window: UIWindow?

        init(action: @escaping () -> Void) {
            self.action = action
        }

        func install(from view: UIView) {
            DispatchQueue.main.async { [weak self, weak view] in
                guard let self, let view, self.recognizer == nil, let window = view.window else { return }
                let tap = UITapGestureRecognizer(target: self, action: #selector(Coordinator.tapped))
                tap.numberOfTouchesRequired = 3
                tap.cancelsTouchesInView = false
                window.addGestureRecognizer(tap)
                self.recognizer = tap
                self.window = window
            }
        }

        func remove() {
            if let recognizer, let window {
                window.removeGestureRecognizer(recognizer)
            }
            recognizer = nil
        }

        @objc func tapped() {
            action()
        }
    }
}
#endif

#Preview {
    HomeController()
}
