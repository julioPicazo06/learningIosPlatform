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
    @State private var modelView: HomeModelView
    @State private var progress: LearningProgress
    @State private var development: DevelopmentSettings
    @State private var selectedCourseID: String
    @State private var path = NavigationPath()
    @State private var hidesCourseBar = false
    @State private var backClaims: [BackClaim] = []
    @State private var developmentNote: String?
    @State private var developmentNoteToken = 0

    init() {
        let progress = LearningProgress(snapshot: ProgressArchive.load())
        progress.onChange = { ProgressArchive.save($0) }
        let modelView = HomeModelView(courses: [], progress: progress)
        _progress = State(initialValue: progress)
        _modelView = State(initialValue: modelView)
        _development = State(initialValue: DevelopmentSettings())
        _selectedCourseID = State(initialValue: "")
    }

    var body: some View {
        VStack(spacing: 0) {
            if !hidesCourseBar {
                CourseBar(
                    avatarAsset: modelView.avatarAssetName,
                    avatarSpecies: modelView.avatarSpecies,
                    name: selectedCourse?.name ?? "Curso",
                    action: openProgress,
                    onBack: backClaims.last?.action,
                    showsDevelopment: development.skipsChallenges
                )
            }
            NavigationStack(path: $path) {
                Group {
                    if let course = selectedCourse {
                        CourseController(course: course, progress: progress, development: development)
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
        .overlay(alignment: .bottom) {
            if let developmentNote {
                Text(developmentNote)
                    .font(AppTheme.captionBoldFont)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(AppTheme.courseAccent, in: Capsule())
                    .padding(.bottom, 28)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: developmentNote)
        .background {
            #if os(iOS)
            ThreeFingerTap(action: toggleDevelopment)
            #endif
        }
        .task {
            await loadCatalogIfNeeded()
        }
    }

    private func loadCatalogIfNeeded() async {
        guard modelView.rows.isEmpty else { return }
        let courses = await Task.detached(priority: .userInitiated) {
            CatalogArchive.load()
        }.value
        guard !courses.isEmpty else { return }
        modelView.use(courses)
        if selectedCourseID.isEmpty {
            selectedCourseID = courses[0].id
        }
    }

    private func toggleDevelopment() {
        development.skipsChallenges.toggle()
        developmentNoteToken += 1
        let token = developmentNoteToken
        developmentNote = development.skipsChallenges
            ? "Modo desarrollo activo"
            : "Modo desarrollo apagado"
        Task {
            try? await Task.sleep(for: .seconds(1.6))
            if developmentNoteToken == token {
                developmentNote = nil
            }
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
