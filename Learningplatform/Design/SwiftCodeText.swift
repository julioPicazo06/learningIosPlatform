import SwiftUI

enum CodeTokenKind: Equatable {
    case plain
    case keyword
    case typeName
    case string
    case comment
    case number
    case function
}

struct CodeToken: Equatable {
    let text: String
    let kind: CodeTokenKind
}

enum SwiftCodeHighlight {
    private static let keywords: Set<String> = [
        "let", "var", "func", "if", "else", "switch", "case", "default", "return",
        "struct", "class", "enum", "protocol", "extension", "import", "guard",
        "for", "while", "in", "true", "false", "nil", "try", "catch", "throw",
        "throws", "do", "where", "as", "is", "self", "Self", "init", "deinit",
        "some", "any", "async", "await", "actor", "final", "static", "private",
        "public", "internal", "open", "fileprivate", "mutating", "override",
        "weak", "unowned", "lazy", "inout", "break", "continue", "fallthrough",
        "repeat", "defer", "subscript", "convenience", "required", "super",
        "get", "set", "willSet", "didSet", "associatedtype", "typealias",
    ]

    static func tokenize(_ source: String) -> [CodeToken] {
        var tokens: [CodeToken] = []
        var index = source.startIndex
        while index < source.endIndex {
            index = scan(&tokens, source, from: index)
        }
        return tokens
    }

    private static func scan(_ tokens: inout [CodeToken], _ source: String, from start: String.Index) -> String.Index {
        if source[start...].hasPrefix("//") {
            let end = source[start...].firstIndex(of: "\n") ?? source.endIndex
            tokens.append(CodeToken(text: String(source[start..<end]), kind: .comment))
            return end
        }
        if source[start...].hasPrefix("/*") {
            let end = endOfBlockComment(source, from: start)
            tokens.append(CodeToken(text: String(source[start..<end]), kind: .comment))
            return end
        }
        if source[start...].hasPrefix("\"\"\"") {
            return scanString(&tokens, source, from: start, delimiter: "\"\"\"")
        }
        if source[start] == "\"" {
            return scanString(&tokens, source, from: start, delimiter: "\"")
        }
        let character = source[start]
        if character == "$" {
            return scanClosureArgument(&tokens, source, from: start)
        }
        if character.isNumber {
            return scanNumber(&tokens, source, from: start)
        }
        if isIdentStart(character) {
            return scanIdentifier(&tokens, source, from: start)
        }
        tokens.append(CodeToken(text: String(character), kind: .plain))
        return source.index(after: start)
    }

    private static func scanString(
        _ tokens: inout [CodeToken],
        _ source: String,
        from start: String.Index,
        delimiter: String
    ) -> String.Index {
        var index = source.index(start, offsetBy: delimiter.count)
        var chunkStart = start
        while index < source.endIndex {
            if source[index...].hasPrefix("\\(") {
                appendString(&tokens, source, from: chunkStart, to: index)
                let markerEnd = source.index(index, offsetBy: 2)
                tokens.append(CodeToken(text: "\\(", kind: .plain))
                let innerEnd = endOfInterpolation(source, from: markerEnd)
                tokens.append(contentsOf: tokenize(String(source[markerEnd..<innerEnd])))
                if innerEnd < source.endIndex, source[innerEnd] == ")" {
                    tokens.append(CodeToken(text: ")", kind: .plain))
                    index = source.index(after: innerEnd)
                } else {
                    index = innerEnd
                }
                chunkStart = index
                continue
            }
            if source[index] == "\\" {
                index = source.index(after: index)
                if index < source.endIndex {
                    index = source.index(after: index)
                }
                continue
            }
            if source[index...].hasPrefix(delimiter) {
                let end = source.index(index, offsetBy: delimiter.count)
                appendString(&tokens, source, from: chunkStart, to: end)
                return end
            }
            index = source.index(after: index)
        }
        appendString(&tokens, source, from: chunkStart, to: source.endIndex)
        return source.endIndex
    }

    private static func appendString(
        _ tokens: inout [CodeToken],
        _ source: String,
        from start: String.Index,
        to end: String.Index
    ) {
        guard start < end else { return }
        tokens.append(CodeToken(text: String(source[start..<end]), kind: .string))
    }

    private static func endOfInterpolation(_ source: String, from start: String.Index) -> String.Index {
        var index = start
        var depth = 1
        while index < source.endIndex {
            if source[index] == "\"" {
                index = skipQuoted(source, from: index)
                continue
            }
            if source[index] == "(" {
                depth += 1
            } else if source[index] == ")" {
                depth -= 1
                if depth == 0 { return index }
            }
            index = source.index(after: index)
        }
        return source.endIndex
    }

    private static func skipQuoted(_ source: String, from start: String.Index) -> String.Index {
        var index = source.index(after: start)
        while index < source.endIndex {
            if source[index] == "\\" {
                index = source.index(after: index)
                if index < source.endIndex {
                    index = source.index(after: index)
                }
                continue
            }
            if source[index] == "\"" {
                return source.index(after: index)
            }
            index = source.index(after: index)
        }
        return source.endIndex
    }

    private static func endOfBlockComment(_ source: String, from start: String.Index) -> String.Index {
        var index = source.index(start, offsetBy: 2)
        while index < source.endIndex {
            if source[index...].hasPrefix("*/") {
                return source.index(index, offsetBy: 2)
            }
            index = source.index(after: index)
        }
        return source.endIndex
    }

    private static func scanClosureArgument(
        _ tokens: inout [CodeToken],
        _ source: String,
        from start: String.Index
    ) -> String.Index {
        var index = source.index(after: start)
        guard index < source.endIndex, isIdentContinue(source[index]) else {
            tokens.append(CodeToken(text: "$", kind: .plain))
            return index
        }
        while index < source.endIndex, isIdentContinue(source[index]) {
            index = source.index(after: index)
        }
        tokens.append(CodeToken(text: String(source[start..<index]), kind: .keyword))
        return index
    }

    private static func scanNumber(
        _ tokens: inout [CodeToken],
        _ source: String,
        from start: String.Index
    ) -> String.Index {
        var index = source.index(after: start)
        while index < source.endIndex, source[index].isNumber {
            index = source.index(after: index)
        }
        if index < source.endIndex, source[index] == "." {
            let afterDot = source.index(after: index)
            if afterDot < source.endIndex, source[afterDot].isNumber {
                index = source.index(after: afterDot)
                while index < source.endIndex, source[index].isNumber {
                    index = source.index(after: index)
                }
            }
        }
        tokens.append(CodeToken(text: String(source[start..<index]), kind: .number))
        return index
    }

    private static func scanIdentifier(
        _ tokens: inout [CodeToken],
        _ source: String,
        from start: String.Index
    ) -> String.Index {
        var index = source.index(after: start)
        while index < source.endIndex, isIdentContinue(source[index]) {
            index = source.index(after: index)
        }
        let word = String(source[start..<index])
        let kind: CodeTokenKind
        if keywords.contains(word) {
            kind = .keyword
        } else if word.first?.isUppercase == true {
            kind = .typeName
        } else if previousNonSpace(source, before: start) == "." || isCall(source, from: index) {
            kind = .function
        } else {
            kind = .plain
        }
        tokens.append(CodeToken(text: word, kind: kind))
        return index
    }

    private static func isCall(_ source: String, from index: String.Index) -> Bool {
        guard let next = nextNonSpace(source, from: index) else { return false }
        return next == "(" || next == "<" || next == "{"
    }

    private static func nextNonSpace(_ source: String, from index: String.Index) -> Character? {
        var cursor = index
        while cursor < source.endIndex, source[cursor].isWhitespace {
            cursor = source.index(after: cursor)
        }
        guard cursor < source.endIndex else { return nil }
        return source[cursor]
    }

    private static func previousNonSpace(_ source: String, before index: String.Index) -> Character? {
        var cursor = index
        while cursor > source.startIndex {
            cursor = source.index(before: cursor)
            if !source[cursor].isWhitespace {
                return source[cursor]
            }
        }
        return nil
    }

    private static func isIdentStart(_ character: Character) -> Bool {
        character.isLetter || character == "_"
    }

    private static func isIdentContinue(_ character: Character) -> Bool {
        character.isLetter || character.isNumber || character == "_"
    }
}

private struct CodeColors {
    let keyword: Color
    let typeName: Color
    let string: Color
    let comment: Color
    let number: Color
    let function: Color
    let plain: Color

    static func forScheme(_ scheme: ColorScheme) -> CodeColors {
        switch scheme {
        case .dark:
            CodeColors(
                keyword: AppTheme.accent,
                typeName: AppTheme.info,
                string: AppTheme.emphasis,
                comment: AppTheme.inkMuted,
                number: AppTheme.numeric,
                function: AppTheme.success,
                plain: AppTheme.ink
            )
        default:
            CodeColors(
                keyword: Color(red: 0.68, green: 0.13, blue: 0.45),
                typeName: Color(red: 0.08, green: 0.40, blue: 0.62),
                string: Color(red: 0.76, green: 0.22, blue: 0.16),
                comment: Color(red: 0.40, green: 0.45, blue: 0.48),
                number: Color(red: 0.45, green: 0.36, blue: 0.05),
                function: Color(red: 0.15, green: 0.45, blue: 0.12),
                plain: .primary
            )
        }
    }

    func color(for kind: CodeTokenKind) -> Color {
        switch kind {
        case .plain:
            plain
        case .keyword:
            keyword
        case .typeName:
            typeName
        case .string:
            string
        case .comment:
            comment
        case .number:
            number
        case .function:
            function
        }
    }
}

struct SwiftCodeText: View {
    let source: String
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        highlighted
            .font(AppTheme.codeFont)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var highlighted: Text {
        let colors = CodeColors.forScheme(colorScheme)
        var attributed = AttributedString()
        for token in SwiftCodeHighlight.tokenize(source) {
            var run = AttributedString(token.text)
            var attributes = AttributeContainer()
            attributes.foregroundColor = colors.color(for: token.kind)
            if token.kind == .comment {
                attributes.inlinePresentationIntent = .emphasized
            }
            run.mergeAttributes(attributes)
            attributed.append(run)
        }
        return Text(attributed)
    }
}
