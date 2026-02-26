package ohos_app_cangjie_entry_local_test

import std.unittest.testmacro.Expect
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
class TestGame2048Logic {
    let logic = Game2048Logic()

    func emptyBoard(): Array<Int64> {
        return Array<Int64>(16, repeat: 0)
    }

    func boardSum(board: Array<Int64>): Int64 {
        var sum: Int64 = 0
        for (i in 0..16) {
            sum = sum + board[i]
        }
        return sum
    }

    func boardEqual(a: Array<Int64>, b: Array<Int64>): Bool {
        for (i in 0..16) {
            if (a[i] != b[i]) {
                return false
            }
        }
        return true
    }

    @TestCase
    func mergeLineShouldNotDoubleMerge(): Unit {
        let board = this.emptyBoard()
        board[0] = 2
        board[1] = 2
        board[2] = 2
        board[3] = 2

        let result = this.logic.moveLeft(board)
        @Expect(result.moved)
        @Expect(result.gained == 8)
        @Expect(result.board[0] == 4)
        @Expect(result.board[1] == 4)
        @Expect(result.board[2] == 0)
        @Expect(result.board[3] == 0)
    }

    @TestCase
    func moveRightShouldMergeInCorrectOrder(): Unit {
        let board = this.emptyBoard()
        board[0] = 2
        board[1] = 2
        board[2] = 2
        board[3] = 0

        let result = this.logic.moveRight(board)
        @Expect(result.moved)
        @Expect(result.gained == 4)
        @Expect(result.board[0] == 0)
        @Expect(result.board[1] == 0)
        @Expect(result.board[2] == 2)
        @Expect(result.board[3] == 4)
    }

    @TestCase
    func moveUpShouldMergeByColumn(): Unit {
        let board = this.emptyBoard()
        board[0] = 2
        board[8] = 2
        board[12] = 2

        let result = this.logic.moveUp(board)
        @Expect(result.moved)
        @Expect(result.gained == 4)
        @Expect(result.board[0] == 4)
        @Expect(result.board[4] == 2)
        @Expect(result.board[8] == 0)
        @Expect(result.board[12] == 0)
    }

    @TestCase
    func moveResultShouldExposeTraceForAnimation(): Unit {
        let board = this.emptyBoard()
        board[0] = 2
        board[2] = 2
        board[3] = 2

        let result = this.logic.moveLeft(board)
        @Expect(result.board[0] == 4)
        @Expect(result.board[1] == 2)
        @Expect(result.mergedFlags[0])
        @Expect(!result.mergedFlags[1])
        @Expect(result.fromIndex[0] == 2)
        @Expect(result.fromIndex[1] == 3)
    }

    @TestCase
    func refreshStateShouldDetectGameOver(): Unit {
        let board = this.emptyBoard()
        board[0] = 2; board[1] = 4; board[2] = 2; board[3] = 4
        board[4] = 4; board[5] = 2; board[6] = 4; board[7] = 2
        board[8] = 2; board[9] = 4; board[10] = 2; board[11] = 4
        board[12] = 4; board[13] = 2; board[14] = 4; board[15] = 2

        let state = this.logic.refreshState(board, false)
        @Expect(state.isGameOver)
        @Expect(state.statusText == "Game Over")
    }

    @TestCase
    func randomMoveShouldKeepTileSumInvariant(): Unit {
        var seed: Int64 = 24681357
        var round: Int64 = 0
        while (round < 1000) {
            let board = this.emptyBoard()
            for (i in 0..16) {
                seed = (seed * 1103515245 + 12345) % 2147483647
                let bucket = seed % 6
                if (bucket == 0 || bucket == 1) {
                    board[i] = 0
                } else if (bucket == 2 || bucket == 3) {
                    board[i] = 2
                } else if (bucket == 4) {
                    board[i] = 4
                } else {
                    board[i] = 8
                }
            }

            let beforeSum = this.boardSum(board)
            for (direction in 0..4) {
                let result = this.logic.move(board, direction)
                @Expect(this.boardSum(result.board) == beforeSum)
                if (!result.moved) {
                    @Expect(this.boardEqual(result.board, board))
                }
            }
            round = round + 1
        }
    }
}

@Test
class TestSwipeTracker {
    @TestCase
    func swipeShouldTriggerOnceOnUp(): Unit {
        let tracker = SwipeTracker(20.0)
        tracker.onDown(0.0, 0.0)
        tracker.onMove(12.0, 3.0)
        tracker.onMove(40.0, 5.0)
        let direction = tracker.onUp(false, 0.0, 0.0)
        @Expect(direction == 3)

        let secondEnd = tracker.onUp(false, 0.0, 0.0)
        @Expect(secondEnd == -1)
    }

    @TestCase
    func swipeShouldIgnoreTinyDistance(): Unit {
        let tracker = SwipeTracker(20.0)
        tracker.onDown(100.0, 100.0)
        let direction = tracker.onUp(true, 110.0, 109.0)
        @Expect(direction == -1)
    }

    @TestCase
    func swipeShouldUseEndPointWhenNoMoveEvent(): Unit {
        let tracker = SwipeTracker(20.0)
        tracker.onDown(120.0, 100.0)
        let direction = tracker.onUp(true, 60.0, 102.0)
        @Expect(direction == 2)
    }
}
