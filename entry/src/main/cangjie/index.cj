package ohos_app_cangjie_entry

import ohos.base.*
import ohos.arkui.component.*
import ohos.arkui.state_management.*
import ohos.arkui.state_macro_manage.*
import std.collection.{ ArrayList }

class TouchPoint {
    var hasPoint: Bool
    var x: Float64
    var y: Float64

    public init(hasPoint: Bool, x: Float64, y: Float64) {
        this.hasPoint = hasPoint
        this.x = x
        this.y = y
    }
}

@Entry
@Component
class EntryView {
    let tileSize: Int64 = 64
    let tileGap: Int64 = 8
    let moveAnimDuration: Int32 = 120
    let mergeScale: Float32 = 1.16
    let spawnScale: Float32 = 0.72
    let logic = Game2048Logic()
    let swipeTracker = SwipeTracker(12.0)

    @State var board: Array<Int64> = Array<Int64>(16, repeat: 0)
    @State var score: Int64 = 0
    @State var bestScore: Int64 = 0
    @State var statusText: String = "Swipe to move"
    @State var hasWon: Bool = false
    @State var isGameOver: Bool = false
    @State var rng: Int64 = 13579
    @State var tileOffsetX: Array<Float64> = Array<Float64>(16, repeat: 0.0)
    @State var tileOffsetY: Array<Float64> = Array<Float64>(16, repeat: 0.0)
    @State var tileScale: Array<Float32> = Array<Float32>(16, repeat: 1.0)

    protected override func aboutToAppear() {
        this.newGame()
        ()
    }

    func newGame() {
        this.board = Array<Int64>(16, repeat: 0)
        this.score = 0
        this.hasWon = false
        this.isGameOver = false
        this.statusText = "Swipe to move"
        this.resetTileEffects()
        this.spawnRandomTile()
        this.spawnRandomTile()
        this.refreshGameState()
    }

    func zeroOffsetArray(): Array<Float64> {
        return Array<Float64>(16, repeat: 0.0)
    }

    func oneScaleArray(): Array<Float32> {
        return Array<Float32>(16, repeat: 1.0)
    }

    func resetTileEffects() {
        this.tileOffsetX = this.zeroOffsetArray()
        this.tileOffsetY = this.zeroOffsetArray()
        this.tileScale = this.oneScaleArray()
    }

    func nextRandom(mod: Int64): Int64 {
        this.rng = (this.rng * 1103515245 + 12345) % 2147483647
        if (this.rng < 0) {
            this.rng = -this.rng
        }
        if (mod <= 0) {
            return 0
        }
        return this.rng % mod
    }

    func spawnRandomTile(): Int64 {
        let emptyIndices = ArrayList<Int64>()
        for (i in 0..16) {
            if (this.board[i] == 0) {
                emptyIndices.add(i)
            }
        }
        if (emptyIndices.size == 0) {
            return -1
        }

        let targetPos = this.nextRandom(emptyIndices.size)
        let value = if (this.nextRandom(10) == 0) { 4 } else { 2 }
        let nextBoard = this.logic.cloneBoard(this.board)
        let spawnIndex = emptyIndices[targetPos]
        nextBoard[spawnIndex] = value
        this.board = nextBoard
        return spawnIndex
    }

    func refreshGameState() {
        let state = this.logic.refreshState(this.board, this.hasWon)
        this.hasWon = state.hasWon
        this.isGameOver = state.isGameOver
        this.statusText = state.statusText
    }

    func resolveTouchPoint(event: TouchEvent): TouchPoint {
        // Prefer changedTouches for Up/Cancel; fallback to touches for compatibility.
        if (event.changedTouches.size > 0) {
            return TouchPoint(
                true,
                Float64(event.changedTouches[0].x),
                Float64(event.changedTouches[0].y)
            )
        }
        if (event.touches.size > 0) {
            return TouchPoint(
                true,
                Float64(event.touches[0].x),
                Float64(event.touches[0].y)
            )
        }
        return TouchPoint(false, 0.0, 0.0)
    }

    func finishSwipe(point: TouchPoint) {
        // A gesture is committed once on Up/Cancel.
        let direction = this.swipeTracker.onUp(point.hasPoint, point.x, point.y)
        if (direction >= 0) {
            this.performMove(direction)
        }
    }

    func playMoveAnimation(result: MoveResult, spawnIndex: Int64) {
        // Render the "from -> to" delta first, then animate offsets/scales back to identity.
        let startX = this.zeroOffsetArray()
        let startY = this.zeroOffsetArray()
        let startScale = this.oneScaleArray()
        let cellSpan = this.tileSize + this.tileGap

        for (dest in 0..16) {
            if (result.board[dest] == 0) {
                continue
            }
            let src = result.fromIndex[dest]
            if (src >= 0) {
                let srcRow = src / this.logic.boardSize
                let srcCol = src % this.logic.boardSize
                let destRow = dest / this.logic.boardSize
                let destCol = dest % this.logic.boardSize
                startX[dest] = Float64((srcCol - destCol) * cellSpan)
                startY[dest] = Float64((srcRow - destRow) * cellSpan)
            }
            if (result.mergedFlags[dest]) {
                startScale[dest] = this.mergeScale
            }
        }

        if (spawnIndex >= 0 && spawnIndex < 16) {
            startScale[spawnIndex] = this.spawnScale
        }

        this.tileOffsetX = startX
        this.tileOffsetY = startY
        this.tileScale = startScale

        getUIContext().animateTo(AnimateParam(duration: this.moveAnimDuration, curve: Curve.EaseOut), { =>
            this.tileOffsetX = this.zeroOffsetArray()
            this.tileOffsetY = this.zeroOffsetArray()
            this.tileScale = this.oneScaleArray()
        })
    }

    func performMove(direction: Int64) {
        if (this.isGameOver) {
            return
        }

        let result = this.logic.move(this.board, direction)
        if (!result.moved) {
            this.refreshGameState()
            return
        }

        this.board = result.board
        this.score = this.score + result.gained
        if (this.score > this.bestScore) {
            this.bestScore = this.score
        }

        let spawnIndex = this.spawnRandomTile()
        this.refreshGameState()
        this.playMoveAnimation(result, spawnIndex)
    }

    func tileColor(value: Int64): UInt32 {
        match (value) {
            case 0 => 0xCDC1B4
            case 2 => 0xEEE4DA
            case 4 => 0xEDE0C8
            case 8 => 0xF2B179
            case 16 => 0xF59563
            case 32 => 0xF67C5F
            case 64 => 0xF65E3B
            case 128 => 0xEDCF72
            case 256 => 0xEDCC61
            case 512 => 0xEDC850
            case 1024 => 0xEDC53F
            case 2048 => 0xEDC22E
            case _ => 0x3C3A32
        }
    }

    func tileTextColor(value: Int64): UInt32 {
        if (value <= 4) {
            return 0x776E65
        }
        return 0xF9F6F2
    }

    func tileLabel(value: Int64): String {
        if (value == 0) {
            return ""
        }
        return value.toString()
    }

    @Builder
    func tile(index: Int64) {
        Text(this.tileLabel(this.board[index]))
            .width(this.tileSize.vp)
            .height(this.tileSize.vp)
            .lineHeight(this.tileSize.vp)
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .textAlign(TextAlign.Center)
            .fontColor(this.tileTextColor(this.board[index]))
            .backgroundColor(this.tileColor(this.board[index]))
            .borderRadius(6.vp)
            .translate(x: this.tileOffsetX[index], y: this.tileOffsetY[index])
            .scale(x: this.tileScale[index], y: this.tileScale[index])
    }

    func build(): Unit {
        Column(space: 10) {
            Text("2048")
                .fontSize(44)
                .fontWeight(FontWeight.Bold)
                .fontColor(0x776E65)

            Row(space: 10) {
                Column(space: 2) {
                    Text("SCORE")
                        .fontSize(12)
                        .fontColor(0xEEE4DA)
                    Text(this.score.toString())
                        .fontSize(18)
                        .fontWeight(FontWeight.Bold)
                        .fontColor(0xFFFFFF)
                }
                .width(110.vp)
                .padding(8.vp)
                .backgroundColor(0xBBADA0)
                .borderRadius(8.vp)

                Column(space: 2) {
                    Text("BEST")
                        .fontSize(12)
                        .fontColor(0xEEE4DA)
                    Text(this.bestScore.toString())
                        .fontSize(18)
                        .fontWeight(FontWeight.Bold)
                        .fontColor(0xFFFFFF)
                }
                .width(110.vp)
                .padding(8.vp)
                .backgroundColor(0xBBADA0)
                .borderRadius(8.vp)
            }

            Text(this.statusText)
                .fontSize(14)
                .fontColor(0x776E65)

            Column(space: this.tileGap) {
                Row(space: this.tileGap) {
                    this.tile(0)
                    this.tile(1)
                    this.tile(2)
                    this.tile(3)
                }
                Row(space: this.tileGap) {
                    this.tile(4)
                    this.tile(5)
                    this.tile(6)
                    this.tile(7)
                }
                Row(space: this.tileGap) {
                    this.tile(8)
                    this.tile(9)
                    this.tile(10)
                    this.tile(11)
                }
                Row(space: this.tileGap) {
                    this.tile(12)
                    this.tile(13)
                    this.tile(14)
                    this.tile(15)
                }
            }
            .padding(8.vp)
            .backgroundColor(0xBBADA0)
            .borderRadius(10.vp)
            .onTouch({ event =>
                let point = this.resolveTouchPoint(event)
                if (event.eventType == TouchType.Down) {
                    if (point.hasPoint) {
                        this.swipeTracker.onDown(point.x, point.y)
                    }
                } else if (event.eventType == TouchType.Move) {
                    if (point.hasPoint) {
                        this.swipeTracker.onMove(point.x, point.y)
                    }
                } else if (event.eventType == TouchType.Up) {
                    this.finishSwipe(point)
                } else if (event.eventType == TouchType.Cancel) {
                    this.finishSwipe(point)
                }
            })

            Button("New Game")
                .width(160.vp)
                .onClick({ e => this.newGame() })
        }
        .width(100.percent)
        .height(100.percent)
        .justifyContent(FlexAlign.Start)
        .alignItems(HorizontalAlign.Center)
        .padding(top: 24.vp, right: 12.vp, bottom: 12.vp, left: 12.vp)
        .backgroundColor(0xFAF8EF)
    }
}
