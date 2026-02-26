package ohos_app_cangjie_entry_local_test

import std.collection.{ ArrayList }

public class MoveResult {
    public var board: Array<Int64>
    public var moved: Bool
    public var gained: Int64
    // For animation: destination cell -> source cell index, -1 if no source.
    public var fromIndex: Array<Int64>
    // For animation: destination cell was produced by a merge.
    public var mergedFlags: Array<Bool>

    public init(
        board: Array<Int64>,
        moved: Bool,
        gained: Int64,
        fromIndex: Array<Int64>,
        mergedFlags: Array<Bool>
    ) {
        this.board = board
        this.moved = moved
        this.gained = gained
        this.fromIndex = fromIndex
        this.mergedFlags = mergedFlags
    }
}

class LineTraceResult {
    var values: Array<Int64>
    var gained: Int64
    var fromIndex: Array<Int64>
    var mergedFlags: Array<Bool>

    public init(values: Array<Int64>, gained: Int64, fromIndex: Array<Int64>, mergedFlags: Array<Bool>) {
        this.values = values
        this.gained = gained
        this.fromIndex = fromIndex
        this.mergedFlags = mergedFlags
    }
}

public class GameStateInfo {
    public var hasWon: Bool
    public var isGameOver: Bool
    public var statusText: String

    public init(hasWon: Bool, isGameOver: Bool, statusText: String) {
        this.hasWon = hasWon
        this.isGameOver = isGameOver
        this.statusText = statusText
    }
}

public class Game2048Logic {
    public let boardSize: Int64 = 4
    public let boardCellCount: Int64 = 16

    public init() {}

    public func cloneBoard(src: Array<Int64>): Array<Int64> {
        let copied = Array<Int64>(this.boardCellCount, repeat: 0)
        for (i in 0..this.boardCellCount) {
            copied[i] = src[i]
        }
        return copied
    }

    func mergeLineLeftTrace(
        v0: Int64,
        v1: Int64,
        v2: Int64,
        v3: Int64,
        i0: Int64,
        i1: Int64,
        i2: Int64,
        i3: Int64
    ): LineTraceResult {
        // Important: `0..n` is right-open in Cangjie, so all board loops below use 0..4 / 0..16.
        let compactValues = ArrayList<Int64>()
        let compactIndex = ArrayList<Int64>()
        if (v0 > 0) {
            compactValues.add(v0)
            compactIndex.add(i0)
        }
        if (v1 > 0) {
            compactValues.add(v1)
            compactIndex.add(i1)
        }
        if (v2 > 0) {
            compactValues.add(v2)
            compactIndex.add(i2)
        }
        if (v3 > 0) {
            compactValues.add(v3)
            compactIndex.add(i3)
        }

        let values = Array<Int64>(4, repeat: 0)
        let fromIndex = Array<Int64>(4, repeat: -1)
        let mergedFlags = Array<Bool>(4, repeat: false)
        var gained: Int64 = 0
        var insertAt: Int64 = 0
        var index: Int64 = 0

        while (index < compactValues.size) {
            let current = compactValues[index]
            if (index + 1 < compactValues.size && compactValues[index + 1] == current) {
                values[insertAt] = current * 2
                gained = gained + current * 2
                // Keep the second source index as the visual anchor of the merged tile.
                fromIndex[insertAt] = compactIndex[index + 1]
                mergedFlags[insertAt] = true
                index = index + 2
            } else {
                values[insertAt] = current
                fromIndex[insertAt] = compactIndex[index]
                index = index + 1
            }
            insertAt = insertAt + 1
        }

        return LineTraceResult(values, gained, fromIndex, mergedFlags)
    }

    func emptyFromIndex(): Array<Int64> {
        return Array<Int64>(this.boardCellCount, repeat: -1)
    }

    func emptyMergedFlags(): Array<Bool> {
        return Array<Bool>(this.boardCellCount, repeat: false)
    }

    public func moveLeft(board: Array<Int64>): MoveResult {
        let nextBoard = Array<Int64>(this.boardCellCount, repeat: 0)
        let nextFrom = this.emptyFromIndex()
        let nextMerged = this.emptyMergedFlags()
        var moved: Bool = false
        var gainedTotal: Int64 = 0

        for (row in 0..4) {
            let base = row * this.boardSize
            let result = this.mergeLineLeftTrace(
                board[base],
                board[base + 1],
                board[base + 2],
                board[base + 3],
                base,
                base + 1,
                base + 2,
                base + 3
            )
            gainedTotal = gainedTotal + result.gained
            for (col in 0..4) {
                let index = base + col
                nextBoard[index] = result.values[col]
                nextFrom[index] = result.fromIndex[col]
                nextMerged[index] = result.mergedFlags[col]
                if (nextBoard[index] != board[index]) {
                    moved = true
                }
            }
        }

        return MoveResult(nextBoard, moved, gainedTotal, nextFrom, nextMerged)
    }

    public func moveRight(board: Array<Int64>): MoveResult {
        let nextBoard = Array<Int64>(this.boardCellCount, repeat: 0)
        let nextFrom = this.emptyFromIndex()
        let nextMerged = this.emptyMergedFlags()
        var moved: Bool = false
        var gainedTotal: Int64 = 0

        for (row in 0..4) {
            let base = row * this.boardSize
            let result = this.mergeLineLeftTrace(
                board[base + 3],
                board[base + 2],
                board[base + 1],
                board[base],
                base + 3,
                base + 2,
                base + 1,
                base
            )
            gainedTotal = gainedTotal + result.gained
            for (col in 0..4) {
                let index = base + (3 - col)
                nextBoard[index] = result.values[col]
                nextFrom[index] = result.fromIndex[col]
                nextMerged[index] = result.mergedFlags[col]
                if (nextBoard[index] != board[index]) {
                    moved = true
                }
            }
        }

        return MoveResult(nextBoard, moved, gainedTotal, nextFrom, nextMerged)
    }

    public func moveUp(board: Array<Int64>): MoveResult {
        let nextBoard = Array<Int64>(this.boardCellCount, repeat: 0)
        let nextFrom = this.emptyFromIndex()
        let nextMerged = this.emptyMergedFlags()
        var moved: Bool = false
        var gainedTotal: Int64 = 0

        for (col in 0..4) {
            let result = this.mergeLineLeftTrace(
                board[col],
                board[col + 4],
                board[col + 8],
                board[col + 12],
                col,
                col + 4,
                col + 8,
                col + 12
            )
            gainedTotal = gainedTotal + result.gained
            for (row in 0..4) {
                let index = row * this.boardSize + col
                nextBoard[index] = result.values[row]
                nextFrom[index] = result.fromIndex[row]
                nextMerged[index] = result.mergedFlags[row]
                if (nextBoard[index] != board[index]) {
                    moved = true
                }
            }
        }

        return MoveResult(nextBoard, moved, gainedTotal, nextFrom, nextMerged)
    }

    public func moveDown(board: Array<Int64>): MoveResult {
        let nextBoard = Array<Int64>(this.boardCellCount, repeat: 0)
        let nextFrom = this.emptyFromIndex()
        let nextMerged = this.emptyMergedFlags()
        var moved: Bool = false
        var gainedTotal: Int64 = 0

        for (col in 0..4) {
            let result = this.mergeLineLeftTrace(
                board[col + 12],
                board[col + 8],
                board[col + 4],
                board[col],
                col + 12,
                col + 8,
                col + 4,
                col
            )
            gainedTotal = gainedTotal + result.gained
            for (row in 0..4) {
                let index = (3 - row) * this.boardSize + col
                nextBoard[index] = result.values[row]
                nextFrom[index] = result.fromIndex[row]
                nextMerged[index] = result.mergedFlags[row]
                if (nextBoard[index] != board[index]) {
                    moved = true
                }
            }
        }

        return MoveResult(nextBoard, moved, gainedTotal, nextFrom, nextMerged)
    }

    public func move(board: Array<Int64>, direction: Int64): MoveResult {
        match (direction) {
            case 0 => return this.moveUp(board)
            case 1 => return this.moveDown(board)
            case 2 => return this.moveLeft(board)
            case 3 => return this.moveRight(board)
            case _ => return MoveResult(this.cloneBoard(board), false, 0, this.emptyFromIndex(), this.emptyMergedFlags())
        }
    }

    public func hasEmptyCell(board: Array<Int64>): Bool {
        for (i in 0..this.boardCellCount) {
            if (board[i] == 0) {
                return true
            }
        }
        return false
    }

    public func hasMergeableNeighbor(board: Array<Int64>): Bool {
        for (row in 0..4) {
            for (col in 0..3) {
                let index = row * this.boardSize + col
                if (board[index] == board[index + 1]) {
                    return true
                }
            }
        }

        for (row in 0..3) {
            for (col in 0..4) {
                let index = row * this.boardSize + col
                if (board[index] == board[index + 4]) {
                    return true
                }
            }
        }

        return false
    }

    public func containsTargetTile(board: Array<Int64>): Bool {
        for (i in 0..this.boardCellCount) {
            if (board[i] >= 2048) {
                return true
            }
        }
        return false
    }

    public func refreshState(board: Array<Int64>, hasWon: Bool): GameStateInfo {
        var nextHasWon = hasWon
        if (this.containsTargetTile(board) && !nextHasWon) {
            nextHasWon = true
        }

        let nextGameOver = !this.hasEmptyCell(board) && !this.hasMergeableNeighbor(board)
        let nextStatus = if (nextGameOver) {
            "Game Over"
        } else if (nextHasWon) {
            "You reached 2048! Keep going."
        } else {
            "Swipe to move"
        }

        return GameStateInfo(nextHasWon, nextGameOver, nextStatus)
    }
}

public class SwipeTracker {
    public let swipeThreshold: Float64
    var touchStartX: Float64 = 0.0
    var touchStartY: Float64 = 0.0
    var touchLastX: Float64 = 0.0
    var touchLastY: Float64 = 0.0
    var isTracking: Bool = false

    public init(swipeThreshold: Float64) {
        this.swipeThreshold = swipeThreshold
    }

    public func onDown(x: Float64, y: Float64) {
        this.touchStartX = x
        this.touchStartY = y
        this.touchLastX = x
        this.touchLastY = y
        this.isTracking = true
    }

    public func onMove(x: Float64, y: Float64): Unit {
        if (!this.isTracking) {
            return
        }

        this.touchLastX = x
        this.touchLastY = y
    }

    public func onUp(hasPoint: Bool, x: Float64, y: Float64): Int64 {
        if (!this.isTracking) {
            return -1
        }

        if (hasPoint) {
            this.touchLastX = x
            this.touchLastY = y
        }

        let direction = this.resolveDirection(this.touchLastX - this.touchStartX, this.touchLastY - this.touchStartY)
        this.isTracking = false
        return direction
    }

    func absValue(value: Float64): Float64 {
        if (value >= 0.0) {
            return value
        }
        return -value
    }

    func resolveDirection(deltaX: Float64, deltaY: Float64): Int64 {
        let absX = this.absValue(deltaX)
        let absY = this.absValue(deltaY)

        if (absX < this.swipeThreshold && absY < this.swipeThreshold) {
            return -1
        }

        if (absX > absY) {
            if (deltaX > 0.0) {
                return 3
            }
            return 2
        }

        if (deltaY > 0.0) {
            return 1
        }
        return 0
    }
}


