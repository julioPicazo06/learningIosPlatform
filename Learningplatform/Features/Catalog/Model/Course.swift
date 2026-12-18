nonisolated struct Course: Identifiable, Equatable, Sendable, Codable {
    let id: String
    let name: String
    let emoji: String
    let tagline: String
    let summary: String
    let worlds: [World]
}

nonisolated struct World: Identifiable, Equatable, Sendable, Codable {
    let id: String
    let emoji: String
    let title: String
    let summary: String
    let level: String
    /// Color del mundo, en hexadecimal, como en DevQuest. La vista lo pinta.
    let accentHex: String
    let lessons: [Lesson]
}

nonisolated struct Lesson: Identifiable, Equatable, Sendable, Codable {
    let id: String
    let title: String
    let blocks: [Block]

    /// Índices de los bloques que hay que superar para dar la lección por terminada.
    var requiredBlockIndexes: [Int] {
        blocks.enumerated().compactMap { index, block in
            block.countsTowardCompletion ? index : nil
        }
    }
}

nonisolated struct MatchPair: Equatable, Sendable, Codable {
    let left: String
    let right: String
}

nonisolated struct SortItem: Equatable, Sendable, Codable {
    let text: String
    let bucketIndex: Int
}

nonisolated enum CompareSide: String, Equatable, Sendable, Codable {
    case left
    case right
}

nonisolated enum Block: Equatable, Sendable, Codable {
    case text(String)
    case tip(String)
    case warning(String)
    case code(source: String, title: String?)
    case quiz(question: String, options: [String], answerIndex: Int, explanation: String?)
    case fill(prompt: String, template: String, distractors: [String])
    case order(prompt: String, lines: [String], isCode: Bool)
    case match(prompt: String, pairs: [MatchPair])
    case bug(question: String, source: String, lines: [Int], explanation: String)
    case sort(prompt: String, buckets: [String], items: [SortItem])
    case compare(prompt: String, left: String, right: String, answer: CompareSide, explanation: String)
    case checklist(prompt: String, items: [String])
    case architecture(diagramID: String)
    case widget(name: String)

    /// Texto, consejo, aviso, código, diagrama y simulador explican.
    /// El resto es un reto: cuenta para completar la lección.
    var countsTowardCompletion: Bool {
        switch self {
        case .text, .tip, .warning, .code, .architecture, .widget:
            false
        case .quiz, .fill, .order, .match, .bug, .sort, .compare, .checklist:
            true
        }
    }
}

extension Block {
    private enum Kind: String, Codable {
        case text, tip, warning, code, quiz, fill, order, match
        case bug, sort, compare, checklist, architecture, widget
    }

    private enum Key: String, CodingKey {
        case type, body, source, title, question, options, answerIndex, explanation
        case prompt, template, distractors, lines, isCode, pairs
        case bugLines, buckets, items, left, right, answer, checklist, diagramID, name
    }

    nonisolated func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Key.self)
        switch self {
        case .text(let body):
            try container.encode(Kind.text, forKey: .type)
            try container.encode(body, forKey: .body)
        case .tip(let body):
            try container.encode(Kind.tip, forKey: .type)
            try container.encode(body, forKey: .body)
        case .warning(let body):
            try container.encode(Kind.warning, forKey: .type)
            try container.encode(body, forKey: .body)
        case .code(let source, let title):
            try container.encode(Kind.code, forKey: .type)
            try container.encode(source, forKey: .source)
            try container.encodeIfPresent(title, forKey: .title)
        case .quiz(let question, let options, let answerIndex, let explanation):
            try container.encode(Kind.quiz, forKey: .type)
            try container.encode(question, forKey: .question)
            try container.encode(options, forKey: .options)
            try container.encode(answerIndex, forKey: .answerIndex)
            try container.encodeIfPresent(explanation, forKey: .explanation)
        case .fill(let prompt, let template, let distractors):
            try container.encode(Kind.fill, forKey: .type)
            try container.encode(prompt, forKey: .prompt)
            try container.encode(template, forKey: .template)
            try container.encode(distractors, forKey: .distractors)
        case .order(let prompt, let lines, let isCode):
            try container.encode(Kind.order, forKey: .type)
            try container.encode(prompt, forKey: .prompt)
            try container.encode(lines, forKey: .lines)
            try container.encode(isCode, forKey: .isCode)
        case .match(let prompt, let pairs):
            try container.encode(Kind.match, forKey: .type)
            try container.encode(prompt, forKey: .prompt)
            try container.encode(pairs, forKey: .pairs)
        case .bug(let question, let source, let lines, let explanation):
            try container.encode(Kind.bug, forKey: .type)
            try container.encode(question, forKey: .question)
            try container.encode(source, forKey: .source)
            try container.encode(lines, forKey: .bugLines)
            try container.encode(explanation, forKey: .explanation)
        case .sort(let prompt, let buckets, let items):
            try container.encode(Kind.sort, forKey: .type)
            try container.encode(prompt, forKey: .prompt)
            try container.encode(buckets, forKey: .buckets)
            try container.encode(items, forKey: .items)
        case .compare(let prompt, let left, let right, let answer, let explanation):
            try container.encode(Kind.compare, forKey: .type)
            try container.encode(prompt, forKey: .prompt)
            try container.encode(left, forKey: .left)
            try container.encode(right, forKey: .right)
            try container.encode(answer, forKey: .answer)
            try container.encode(explanation, forKey: .explanation)
        case .checklist(let prompt, let items):
            try container.encode(Kind.checklist, forKey: .type)
            try container.encode(prompt, forKey: .prompt)
            try container.encode(items, forKey: .checklist)
        case .architecture(let diagramID):
            try container.encode(Kind.architecture, forKey: .type)
            try container.encode(diagramID, forKey: .diagramID)
        case .widget(let name):
            try container.encode(Kind.widget, forKey: .type)
            try container.encode(name, forKey: .name)
        }
    }

    nonisolated init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Key.self)
        let kind = try container.decode(Kind.self, forKey: .type)
        switch kind {
        case .text:
            self = .text(try container.decode(String.self, forKey: .body))
        case .tip:
            self = .tip(try container.decode(String.self, forKey: .body))
        case .warning:
            self = .warning(try container.decode(String.self, forKey: .body))
        case .code:
            self = .code(
                source: try container.decode(String.self, forKey: .source),
                title: try container.decodeIfPresent(String.self, forKey: .title)
            )
        case .quiz:
            self = .quiz(
                question: try container.decode(String.self, forKey: .question),
                options: try container.decode([String].self, forKey: .options),
                answerIndex: try container.decode(Int.self, forKey: .answerIndex),
                explanation: try container.decodeIfPresent(String.self, forKey: .explanation)
            )
        case .fill:
            self = .fill(
                prompt: try container.decode(String.self, forKey: .prompt),
                template: try container.decode(String.self, forKey: .template),
                distractors: try container.decode([String].self, forKey: .distractors)
            )
        case .order:
            self = .order(
                prompt: try container.decode(String.self, forKey: .prompt),
                lines: try container.decode([String].self, forKey: .lines),
                isCode: try container.decode(Bool.self, forKey: .isCode)
            )
        case .match:
            self = .match(
                prompt: try container.decode(String.self, forKey: .prompt),
                pairs: try container.decode([MatchPair].self, forKey: .pairs)
            )
        case .bug:
            self = .bug(
                question: try container.decode(String.self, forKey: .question),
                source: try container.decode(String.self, forKey: .source),
                lines: try container.decode([Int].self, forKey: .bugLines),
                explanation: try container.decode(String.self, forKey: .explanation)
            )
        case .sort:
            self = .sort(
                prompt: try container.decode(String.self, forKey: .prompt),
                buckets: try container.decode([String].self, forKey: .buckets),
                items: try container.decode([SortItem].self, forKey: .items)
            )
        case .compare:
            self = .compare(
                prompt: try container.decode(String.self, forKey: .prompt),
                left: try container.decode(String.self, forKey: .left),
                right: try container.decode(String.self, forKey: .right),
                answer: try container.decode(CompareSide.self, forKey: .answer),
                explanation: try container.decode(String.self, forKey: .explanation)
            )
        case .checklist:
            self = .checklist(
                prompt: try container.decode(String.self, forKey: .prompt),
                items: try container.decode([String].self, forKey: .checklist)
            )
        case .architecture:
            self = .architecture(diagramID: try container.decode(String.self, forKey: .diagramID))
        case .widget:
            self = .widget(name: try container.decode(String.self, forKey: .name))
        }
    }
}
