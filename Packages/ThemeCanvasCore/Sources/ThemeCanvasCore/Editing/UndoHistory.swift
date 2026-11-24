import Foundation

/// Snapshot-based undo/redo. Callers record the state *before* each change.
public struct UndoHistory<State: Equatable & Sendable>: Sendable {
    public private(set) var undoStack: [State] = []
    public private(set) var redoStack: [State] = []
    public let limit: Int

    public init(limit: Int = 50) {
        precondition(limit > 0, "Undo limit must be positive")
        self.limit = limit
    }

    public var canUndo: Bool { !undoStack.isEmpty }
    public var canRedo: Bool { !redoStack.isEmpty }

    /// Records the state before a change. Any redo history is discarded.
    public mutating func record(_ state: State) {
        if undoStack.last != state {
            undoStack.append(state)
            if undoStack.count > limit {
                undoStack.removeFirst(undoStack.count - limit)
            }
        }
        redoStack.removeAll()
    }

    /// Returns the previous state, or nil if there is nothing to undo.
    public mutating func undo(from current: State) -> State? {
        guard let previous = undoStack.popLast() else { return nil }
        redoStack.append(current)
        return previous
    }

    /// Returns the next state, or nil if there is nothing to redo.
    public mutating func redo(from current: State) -> State? {
        guard let next = redoStack.popLast() else { return nil }
        undoStack.append(current)
        return next
    }
}
