import Observation

nonisolated struct LessonBlockItem: Identifiable, Equatable, Sendable {
    let id: Int
    let kind: LessonBlockKind
}

nonisolated enum QuizMark: Equatable, Sendable {
    case wrong
    case correct
}

nonisolated struct QuizOption: Identifiable, Equatable, Sendable {
    let id: Int
    let text: String
    let mark: QuizMark?
}

nonisolated enum QuizVerdict: Equatable, Sendable {
    case correct
    case incorrect
}

nonisolated struct FillLine: Identifiable, Equatable, Sendable {
    let id: Int
    let pieces: [FillPiece]
}

nonisolated enum FillPiece: Equatable, Sendable {
    case text(String)
    case blank(index: Int, word: String?)
}

nonisolated struct FillChip: Identifiable, Equatable, Sendable {
    let id: String
    let isUsed: Bool
}

nonisolated struct OrderLine: Identifiable, Equatable, Sendable {
    let id: Int
    let text: String
    let isCode: Bool
}

nonisolated struct MatchChoice: Identifiable, Equatable, Sendable {
    let id: Int
    let text: String
    let isSelected: Bool
    let mark: QuizMark?
}

nonisolated private struct StoredQuizAnswer: Equatable, Sendable {
    var wrongIndexes: Set<Int> = []
    var correctIndex: Int? = nil
}

nonisolated private struct StoredFill: Equatable, Sendable {
    var placed: [Int: String]
    var verdict: QuizVerdict?
}

nonisolated private struct StoredOrder: Equatable, Sendable {
    var pool: [Int]
    var answer: [Int]
    var verdict: QuizVerdict?
}

nonisolated private struct StoredMatch: Equatable, Sendable {
    var rightOrder: [Int]
    var selected: Int?
    var solved: Set<Int>
    var marked: Int?
    var verdict: QuizVerdict?
}

nonisolated private enum FillTemplate {
    static func words(in template: String) -> [String] {
        var words: [String] = []
        var rest = template[...]
        while let open = marker(rest, "[[") {
            rest = rest[rest.index(open, offsetBy: 2)...]
            guard let close = marker(rest, "]]") else { break }
            words.append(String(rest[..<close]))
            rest = rest[rest.index(close, offsetBy: 2)...]
        }
        return words
    }

    static func lines(in template: String, placed: [Int: String]) -> [FillLine] {
        var blankIndex = 0
        var lines: [FillLine] = []
        let rows = template.split(separator: "\n", omittingEmptySubsequences: false)
        for (rowIndex, row) in rows.enumerated() {
            var pieces: [FillPiece] = []
            var rest = row
            while let open = marker(rest, "[[") {
                let prefix = String(rest[..<open])
                if !prefix.isEmpty {
                    pieces.append(.text(prefix))
                }
                rest = rest[rest.index(open, offsetBy: 2)...]
                guard let close = marker(rest, "]]") else { break }
                pieces.append(.blank(index: blankIndex, word: placed[blankIndex]))
                blankIndex += 1
                rest = rest[rest.index(close, offsetBy: 2)...]
            }
            if !rest.isEmpty {
                pieces.append(.text(String(rest)))
            }
            lines.append(FillLine(id: rowIndex, pieces: pieces))
        }
        return lines
    }

    private static func marker(_ source: Substring, _ token: String) -> String.Index? {
        var index = source.startIndex
        while index < source.endIndex {
            if source[index...].hasPrefix(token) {
                return index
            }
            index = source.index(after: index)
        }
        return nil
    }
}

nonisolated enum LessonBlockKind: Equatable, Sendable {
    case text(String)
    case tip(String)
    case warning(String)
    case code(source: String, title: String?)
    case challenge(prompt: String)
    case quiz(question: String, options: [QuizOption], verdict: QuizVerdict?, explanation: String?, earned: String?)
    case fill(prompt: String, lines: [FillLine], chips: [FillChip], verdict: QuizVerdict?, earned: String?)
    case order(prompt: String, pool: [OrderLine], answer: [OrderLine], verdict: QuizVerdict?, earned: String?)
    case match(prompt: String, terms: [MatchChoice], meanings: [MatchChoice], verdict: QuizVerdict?, earned: String?)
    case reference(String)

    init(
        _ block: Block,
        wrongOptions: Set<Int> = [],
        correctOption: Int? = nil,
        placedWords: [Int: String] = [:],
        fillVerdict: QuizVerdict? = nil,
        chipOrder: [String] = [],
        orderPool: [Int] = [],
        orderAnswer: [Int] = [],
        orderVerdict: QuizVerdict? = nil,
        matchRightOrder: [Int] = [],
        matchSelected: Int? = nil,
        matchSolved: Set<Int> = [],
        matchMarked: Int? = nil,
        matchVerdict: QuizVerdict? = nil,
        earned: String? = nil
    ) {
        switch block {
        case .text(let body):
            self = .text(body)
        case .tip(let body):
            self = .tip(body)
        case .warning(let body):
            self = .warning(body)
        case .code(let source, let title):
            self = .code(source: source, title: title)
        case .quiz(let question, let options, _, let explanation):
            let choices = options.enumerated().map { index, text in
                QuizOption(id: index, text: text, mark: Self.mark(index, wrong: wrongOptions, correct: correctOption))
            }
            let verdict: QuizVerdict? = correctOption == nil ? nil : .correct
            self = .quiz(
                question: question,
                options: choices,
                verdict: verdict,
                explanation: verdict == nil ? nil : explanation,
                earned: verdict == nil ? nil : earned
            )
        case .fill(let prompt, let template, _):
            let lines = FillTemplate.lines(in: template, placed: placedWords)
            let used = Set(placedWords.values)
            let chips = chipOrder.map { FillChip(id: $0, isUsed: used.contains($0)) }
            let shownEarned = fillVerdict == .correct ? earned : nil
            self = .fill(prompt: prompt, lines: lines, chips: chips, verdict: fillVerdict, earned: shownEarned)
        case .order(let prompt, let lines, let isCode):
            let pool = orderPool.map { OrderLine(id: $0, text: lines[$0], isCode: isCode) }
            let answer = orderAnswer.map { OrderLine(id: $0, text: lines[$0], isCode: isCode) }
            let shownEarned = orderVerdict == .correct ? earned : nil
            self = .order(
                prompt: prompt,
                pool: pool,
                answer: answer,
                verdict: orderVerdict,
                earned: shownEarned
            )
        case .match(let prompt, let pairs):
            let terms = pairs.enumerated().map { index, pair in
                MatchChoice(
                    id: index,
                    text: pair.left,
                    isSelected: matchSelected == index,
                    mark: matchSolved.contains(index) ? .correct : nil
                )
            }
            let meanings = matchRightOrder.map { index in
                MatchChoice(
                    id: index,
                    text: pairs[index].right,
                    isSelected: false,
                    mark: Self.matchMark(index, solved: matchSolved, marked: matchMarked)
                )
            }
            let shownEarned = matchVerdict == .correct ? earned : nil
            self = .match(
                prompt: prompt,
                terms: terms,
                meanings: meanings,
                verdict: matchVerdict,
                earned: shownEarned
            )
        case .bug(let question, _, _, _):
            self = .challenge(prompt: question)
        case .sort(let prompt, _, _):
            self = .challenge(prompt: prompt)
        case .compare(let prompt, _, _, _, _):
            self = .challenge(prompt: prompt)
        case .checklist(let prompt, _):
            self = .challenge(prompt: prompt)
        case .architecture(let diagramID):
            self = .reference("Diagrama \(diagramID)")
        case .widget(let name):
            self = .reference("Simulador \(name)")
        }
    }

    private static func mark(_ index: Int, wrong: Set<Int>, correct: Int?) -> QuizMark? {
        if index == correct { return .correct }
        if wrong.contains(index) { return .wrong }
        return nil
    }

    private static func matchMark(_ index: Int, solved: Set<Int>, marked: Int?) -> QuizMark? {
        if solved.contains(index) { return .correct }
        if index == marked { return .wrong }
        return nil
    }
}

@Observable
final class LessonModelView {
    private let lesson: Lesson
    private let progress: LearningProgress
    let accentHex: String
    let presenterAsset: String
    private let chipOrder: [Int: [String]]
    private let expectedWords: [Int: [String]]
    private var answers: [Int: StoredQuizAnswer] = [:]
    private var fills: [Int: StoredFill]
    private var orders: [Int: StoredOrder]
    private var matches: [Int: StoredMatch]
    private var earnedThisVisit: [Int: Int] = [:]
    private var lessonReward = 0
    private var announcedLevel: Int?
    private var levelUpMessage: String?
    private let stepGroups: [[Int]]
    private(set) var stepIndex = 0

    init(
        lesson: Lesson,
        progress: LearningProgress,
        accentHex: String = "#A3D53E",
        presenterAsset: String = "profesor_mapache_libro"
    ) {
        self.lesson = lesson
        self.progress = progress
        self.accentHex = accentHex
        self.presenterAsset = presenterAsset
        var order: [Int: [String]] = [:]
        var expected: [Int: [String]] = [:]
        var fills: [Int: StoredFill] = [:]
        for (index, block) in lesson.blocks.enumerated() {
            guard case .fill(_, let template, let distractors) = block else { continue }
            let words = FillTemplate.words(in: template)
            expected[index] = words
            order[index] = (words + distractors).shuffled()
            fills[index] = StoredFill(placed: [:], verdict: nil)
        }
        self.chipOrder = order
        self.expectedWords = expected
        self.fills = fills
        var orders: [Int: StoredOrder] = [:]
        for (index, block) in lesson.blocks.enumerated() {
            guard case .order(_, let lines, _) = block else { continue }
            orders[index] = StoredOrder(pool: Self.shuffledLineIDs(lines.count), answer: [], verdict: nil)
        }
        self.orders = orders
        var matches: [Int: StoredMatch] = [:]
        for (index, block) in lesson.blocks.enumerated() {
            guard case .match(_, let pairs) = block else { continue }
            matches[index] = StoredMatch(
                rightOrder: Self.shuffledLineIDs(pairs.count),
                selected: nil,
                solved: [],
                marked: nil,
                verdict: nil
            )
        }
        self.matches = matches
        self.stepGroups = Self.stepGroups(in: lesson.blocks)
    }

    /// El código que explica un reto viaja en el mismo paso. Un archivo largo se desplaza en la vista.
    private static func stepGroups(in blocks: [Block]) -> [[Int]] {
        var groups: [[Int]] = []
        var codes: [Int] = []
        var notes: [Int] = []
        for (index, block) in blocks.enumerated() {
            switch block {
            case .code:
                codes.append(index)
            case .tip:
                groups.append([index])
            case .warning:
                if codes.isEmpty {
                    groups.append([index])
                } else {
                    notes.append(index)
                }
            case .quiz, .fill, .order, .match:
                groups.append(codes + notes + [index])
                codes.removeAll()
                notes.removeAll()
            default:
                appendLoose(&groups, codes: &codes, notes: &notes)
                groups.append([index])
            }
        }
        appendLoose(&groups, codes: &codes, notes: &notes)
        return groups
    }

    private static func appendLoose(_ groups: inout [[Int]], codes: inout [Int], notes: inout [Int]) {
        for index in codes {
            groups.append([index])
        }
        for index in notes {
            groups.append([index])
        }
        codes.removeAll()
        notes.removeAll()
    }

    var title: String { lesson.title }

    var levelUpLabel: String? { levelUpMessage }

    var readyRewardLabel: String? {
        guard lessonReward > 0 else { return nil }
        return "+\(lessonReward) XP"
    }

    var isReady: Bool {
        let required = lesson.requiredBlockIndexes
        return !required.isEmpty && required.allSatisfy(isSolved)
    }

    var progressLabel: String {
        let required = lesson.requiredBlockIndexes
        let solved = required.filter(isSolved).count
        return "\(solved) de \(required.count)"
    }

    var stepCount: Int { stepGroups.count }

    var stepsCleared: Int {
        guard stepCount > 0 else { return 0 }
        let cleared = min(stepIndex, stepCount) + (canLeaveStep ? 1 : 0)
        return min(cleared, stepCount)
    }

    var currentBlocks: [LessonBlockItem] {
        let items = blocks
        return stepBlockIndexes.compactMap { index in
            items.indices.contains(index) ? items[index] : nil
        }
    }

    /// Hay código de apoyo y un reto en el mismo paso.
    var scrollsReferenceCode: Bool {
        let indexes = stepBlockIndexes
        let hasCode = indexes.contains { index in
            guard lesson.blocks.indices.contains(index) else { return false }
            if case .code = lesson.blocks[index] { return true }
            return false
        }
        return hasCode && indexes.contains(where: stepNeedsSolve)
    }

    var canLeaveStep: Bool {
        let indexes = stepBlockIndexes
        guard !indexes.isEmpty else { return false }
        return indexes.allSatisfy { index in
            !stepNeedsSolve(index) || isSolved(index)
        }
    }

    var isLastStep: Bool {
        stepCount == 0 || stepIndex >= stepCount - 1
    }

    var showsStepBack: Bool {
        stepIndex > 0
    }

    var backButtonTitle: String { "Volver" }

    var stepButtonTitle: String {
        if isLastStep {
            return "Terminar"
        }
        if stepIndex == 0 {
            return "Iniciar"
        }
        return "Continuar"
    }

    var stepCaption: String {
        guard stepGroups.indices.contains(stepIndex) else { return "" }
        return "Paso \(stepIndex + 1) de \(stepCount) · \(stepKindTitle)"
    }

    private var stepBlockIndexes: [Int] {
        guard stepGroups.indices.contains(stepIndex) else { return [] }
        return stepGroups[stepIndex]
    }

    private var stepKindTitle: String {
        guard let index = stepBlockIndexes.last, lesson.blocks.indices.contains(index) else { return "" }
        switch lesson.blocks[index] {
        case .text:
            return "Lectura"
        case .tip:
            return "Consejo"
        case .warning:
            return "Aviso"
        case .code:
            return "Código"
        case .quiz:
            return "Ejercicio"
        case .fill:
            return "Completa"
        case .order:
            return "Ordena"
        case .match:
            return "Relaciona"
        case .bug, .sort, .compare, .checklist:
            return "Reto"
        case .architecture:
            return "Diagrama"
        case .widget:
            return "Simulador"
        }
    }

    func advanceStep() {
        guard canLeaveStep, stepIndex + 1 < stepCount else { return }
        stepIndex += 1
    }

    func forceAdvance() {
        guard stepIndex + 1 < stepCount else { return }
        stepIndex += 1
    }

    /// Marca la lección lista sin exigir los retos. Lo usa el modo desarrollo.
    func completeWithoutChallenges() {
        let previous = progress.level
        let bonus = progress.markReady(lessonID: lesson.id)
        noteLevelChange(from: previous)
        if bonus > 0 {
            lessonReward = bonus
        }
    }

    func retreatStep() {
        guard stepIndex > 0 else { return }
        stepIndex -= 1
    }

    private func stepNeedsSolve(_ blockID: Int) -> Bool {
        guard lesson.blocks.indices.contains(blockID) else { return false }
        switch lesson.blocks[blockID] {
        case .quiz, .fill, .order, .match:
            return true
        default:
            return false
        }
    }

    var blocks: [LessonBlockItem] {
        lesson.blocks.enumerated().map { index, block in
            let answer = answers[index]
            let fill = fills[index]
            let order = orders[index]
            let match = matches[index]
            return LessonBlockItem(
                id: index,
                kind: LessonBlockKind(
                    block,
                    wrongOptions: answer?.wrongIndexes ?? [],
                    correctOption: answer?.correctIndex,
                    placedWords: fill?.placed ?? [:],
                    fillVerdict: fill?.verdict,
                    chipOrder: chipOrder[index] ?? [],
                    orderPool: order?.pool ?? [],
                    orderAnswer: order?.answer ?? [],
                    orderVerdict: order?.verdict,
                    matchRightOrder: match?.rightOrder ?? [],
                    matchSelected: match?.selected,
                    matchSolved: match?.solved ?? [],
                    matchMarked: match?.marked,
                    matchVerdict: match?.verdict,
                    earned: earnedLabel(for: index)
                )
            )
        }
    }

    func choose(blockID: Int, optionIndex: Int) {
        guard lesson.blocks.indices.contains(blockID) else { return }
        guard case .quiz(_, let options, let answerIndex, _) = lesson.blocks[blockID] else { return }
        guard options.indices.contains(optionIndex) else { return }
        var answer = answers[blockID] ?? StoredQuizAnswer()
        guard answer.correctIndex == nil else { return }
        guard !answer.wrongIndexes.contains(optionIndex) else { return }
        if optionIndex == answerIndex {
            answer.correctIndex = optionIndex
            answers[blockID] = answer
            grant(blockID)
        } else {
            progress.recordFailure(lessonID: lesson.id, blockID: blockID)
            answer.wrongIndexes.insert(optionIndex)
            answers[blockID] = answer
        }
        recordReadyIfNeeded()
    }

    func place(blockID: Int, word: String) {
        guard var fill = fills[blockID], fill.verdict == nil else { return }
        guard let order = chipOrder[blockID], order.contains(word) else { return }
        guard !fill.placed.values.contains(word) else { return }
        guard let expected = expectedWords[blockID] else { return }
        guard let blank = expected.indices.first(where: { fill.placed[$0] == nil }) else { return }
        fill.placed[blank] = word
        fills[blockID] = fill
    }

    func clear(blockID: Int, blankIndex: Int) {
        guard var fill = fills[blockID], fill.verdict != .correct else { return }
        fill.placed[blankIndex] = nil
        fill.verdict = nil
        fills[blockID] = fill
    }

    func take(blockID: Int, lineID: Int) {
        guard var order = orders[blockID], order.verdict != .correct else { return }
        guard let index = order.pool.firstIndex(of: lineID) else { return }
        order.pool.remove(at: index)
        order.answer.append(lineID)
        order.verdict = nil
        orders[blockID] = order
    }

    func returnLine(blockID: Int, lineID: Int) {
        guard var order = orders[blockID], order.verdict != .correct else { return }
        guard let index = order.answer.firstIndex(of: lineID) else { return }
        order.answer.remove(at: index)
        order.pool.append(lineID)
        order.verdict = nil
        orders[blockID] = order
    }

    func selectTerm(blockID: Int, pairID: Int) {
        guard var match = matches[blockID], match.verdict != .correct else { return }
        guard case .match(_, let pairs) = lesson.blocks[blockID] else { return }
        guard pairs.indices.contains(pairID), !match.solved.contains(pairID) else { return }
        match.selected = pairID
        match.marked = nil
        matches[blockID] = match
    }

    func pairMeaning(blockID: Int, pairID: Int) {
        guard var match = matches[blockID], match.verdict != .correct else { return }
        guard let selected = match.selected, !match.solved.contains(pairID) else { return }
        guard case .match(_, let pairs) = lesson.blocks[blockID], pairs.indices.contains(pairID) else { return }
        if selected == pairID {
            match.solved.insert(pairID)
            match.selected = nil
            match.marked = nil
            if match.solved.count == pairs.count {
                match.verdict = .correct
                matches[blockID] = match
                grant(blockID)
                recordReadyIfNeeded()
            } else {
                matches[blockID] = match
            }
        } else {
            progress.recordFailure(lessonID: lesson.id, blockID: blockID)
            match.marked = pairID
            matches[blockID] = match
        }
    }

    func check(blockID: Int) {
        if orders[blockID] != nil {
            checkOrder(blockID)
            return
        }
        guard var fill = fills[blockID], fill.verdict == nil else { return }
        guard let expected = expectedWords[blockID], !expected.isEmpty else { return }
        guard expected.indices.allSatisfy({ fill.placed[$0] != nil }) else { return }
        let isCorrect = expected.indices.allSatisfy { fill.placed[$0] == expected[$0] }
        if isCorrect {
            fill.verdict = .correct
            fills[blockID] = fill
            grant(blockID)
        } else {
            progress.recordFailure(lessonID: lesson.id, blockID: blockID)
            fill.verdict = .incorrect
            fills[blockID] = fill
        }
        recordReadyIfNeeded()
    }

    private func checkOrder(_ blockID: Int) {
        guard var order = orders[blockID], order.verdict == nil else { return }
        guard case .order(_, let lines, _) = lesson.blocks[blockID] else { return }
        guard order.pool.isEmpty, order.answer.count == lines.count else { return }
        if order.answer == Array(lines.indices) {
            order.verdict = .correct
            orders[blockID] = order
            grant(blockID)
        } else {
            progress.recordFailure(lessonID: lesson.id, blockID: blockID)
            order.verdict = .incorrect
            orders[blockID] = order
        }
        recordReadyIfNeeded()
    }

    private static func shuffledLineIDs(_ count: Int) -> [Int] {
        let correct = Array(0..<count)
        guard count > 1 else { return correct }
        var mixed = correct.shuffled()
        var tries = 0
        while mixed == correct && tries < 10 {
            mixed = correct.shuffled()
            tries += 1
        }
        return mixed
    }

    private func isSolved(_ blockID: Int) -> Bool {
        if answers[blockID]?.correctIndex != nil { return true }
        if fills[blockID]?.verdict == .correct { return true }
        if orders[blockID]?.verdict == .correct { return true }
        if matches[blockID]?.verdict == .correct { return true }
        return false
    }

    private func grant(_ blockID: Int) {
        let previous = progress.level
        let gained = progress.award(lessonID: lesson.id, blockID: blockID)
        noteLevelChange(from: previous)
        guard gained > 0 else { return }
        earnedThisVisit[blockID] = gained
    }

    private func earnedLabel(for blockID: Int) -> String? {
        guard let amount = earnedThisVisit[blockID] else { return nil }
        return "+\(amount) XP"
    }

    private func recordReadyIfNeeded() {
        guard isReady else { return }
        let previous = progress.level
        let bonus = progress.markReady(lessonID: lesson.id)
        noteLevelChange(from: previous)
        guard bonus > 0 else { return }
        lessonReward = bonus
    }

    private func noteLevelChange(from previous: Int) {
        let current = progress.level
        guard current > previous, announcedLevel != current else { return }
        announcedLevel = current
        levelUpMessage = "Nivel \(current): \(progress.levelTitle)"
    }
}
