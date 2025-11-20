import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = GameViewModel()
    var body: some View {
        ZStack{
            Color.black
               VStack{
            
                   Text("2048")
                       .font(.largeTitle)
                       .fontWeight(.bold)
                       .padding()
                VStack(spacing: 8) {
                    ForEach(0..<4) { row in
                        HStack(spacing: 8) {
                            ForEach(0..<4) { column in
                                TileView(tile: viewModel.tiles[row][column])
                            }
                        }
                    }
                }
                .padding()
                .background(Color.black)
                .cornerRadius(8)
                .gesture(DragGesture()
                    .onEnded { gesture in
                        let translation = gesture.translation
                        if abs(translation.width) > abs(translation.height) {
                            if translation.width > 0 {
                                viewModel.move(.right)
                            } else {
                                viewModel.move(.left)
                            }
                        } else {
                            if translation.height > 0 {
                                viewModel.move(.down)
                            } else {
                                viewModel.move(.up)
                            }
                        }
                    })
                
                Menu ("Score") {
                    Text("\(viewModel.score)")
                        .font(.title)
                        .padding()
                }
                .foregroundStyle(.black)
                
                Button(action: {
                    viewModel.resetGame()
                }) {
                    Text("Recommencer")
                        .font(.title)
                        .padding()
                        .background(Color.red)
                        .foregroundColor(.black)
                        .cornerRadius(10)
                }
                .padding()
        }
        }
        .padding()
    }
}

struct TileView: View {
    let tile: Tile
    
    var body: some View {
        Text(tile.value == 0 ? "" : "\(tile.value)")
            .font(.largeTitle)
            .frame(width: 70, height: 70)
            .background(tile.value == 0 ? Color.gray : tileColor(for: tile.value))
            .cornerRadius(8)
    }
    
    private func tileColor(for value: Int) -> Color {
        switch value {
        case 2: return Color.green case 4: return Color.blue case 8: return Color.mint case 16: return Color.purple case 32: return Color.red.opacity(0.5) case 64: return Color.orange case 128: return Color.yellow.opacity(0.7) case 256: return Color.blue.opacity(0.8) case 512: return Color.blue.opacity(0.9) case 1024: return Color.blue.opacity(1.0) case 2048: return Color.blue.opacity(1.0) default: return Color.blue.opacity(0.1)
        }
    }
}

class GameViewModel: ObservableObject {
    @Published var tiles: [[Tile]] = Array(repeating: Array(repeating: Tile(), count: 4), count: 4)
    @Published var score: Int = 0
    
    init() {
        resetGame()
    }
    
    func move(_ direction: Direction) {
        var moved = false
        switch direction {
        case .up:
            moved = moveUp()
            
        case .down:
            moved = moveDown()
        case .left:
            moved = moveLeft()
        case .right:
            moved = moveRight()
        }
        
        if moved {
            addNewTile()
            checkGameOver()
        }
    }
    
    private func moveUp() -> Bool {
        var moved = false
        for column in 0..<4 {
            for row in 1..<4 {
                if tiles[row][column].value != 0 {
                    var position = row
                    while position > 0 && (tiles[position - 1][column].value == 0 || tiles[position - 1][column].value == tiles[position][column].value) {
                        if tiles[position - 1][column].value == tiles[position][column].value {
                            tiles[position - 1][column].value *= 2
                            tiles[position][column].value = 0
                            score += tiles[position - 1][column].value
                            moved = true
                            break
                        }
                        tiles[position - 1][column].value = tiles[position][column].value
                        tiles[position][column].value = 0
                        position -= 1
                        moved = true
                        
                    }
                }
            }
        }
        AnyTransition(.slide)
        return moved
        
    }
    
    private func moveDown() -> Bool {
        var moved = false
        for column in 0..<4 {
            for row in (0..<3).reversed() {
                if tiles[row][column].value != 0 {
                    var position = row
                    while position < 3 && (tiles[position + 1][column].value == 0 || tiles[position + 1][column].value == tiles[position][column].value) {
                        if tiles[position + 1][column].value == tiles[position][column].value {
                            tiles[position + 1][column].value *= 2
                            tiles[position][column].value = 0
                            score += tiles[position + 1][column].value
                            moved = true
                            break
                        }
                        tiles[position + 1][column].value = tiles[position][column].value
                        tiles[position][column].value = 0
                        position += 1
                        moved = true
                    }
                }
            }
        }
        return moved
    }
    
    private func moveLeft() -> Bool {
        var moved = false
        for row in 0..<4 {
            for column in 1..<4 {
                if tiles[row][column].value != 0 {
                    var position = column
                    while position > 0 && (tiles[row][position - 1].value == 0 || tiles[row][position - 1].value == tiles[row][position].value) {
                        if tiles[row][position - 1].value == tiles[row][position].value {
                            tiles[row][position - 1].value *= 2
                            tiles[row][position].value = 0
                            score += tiles[row][position - 1].value
                            moved = true
                            break
                        }
                        tiles[row][position - 1].value = tiles[row][position].value
                        tiles[row][position].value = 0
                        position -= 1
                        moved = true
                    }
                }
            }
        }
        return moved
    }
    
    private func moveRight() -> Bool {
        var moved = false
        for row in 0..<4 {
            for column in (0..<3).reversed() {
                if tiles[row][column].value != 0 {
                    var position = column
                    while position < 3 && (tiles[row][position + 1].value == 0 || tiles[row][position + 1].value == tiles[row][position].value) {
                        if tiles[row][position + 1].value == tiles[row][position].value {
                            tiles[row][position + 1].value *= 2
                            tiles[row][position].value = 0
                            score += tiles[row][position + 1].value
                            moved = true
                            break
                        }
                        tiles[row][position + 1].value = tiles[row][position].value
                        tiles[row][position].value = 0
                        position += 1
                        moved = true
                    }
                }
            }
        }
        return moved
    }
    
    func resetGame() {
        tiles = Array(repeating: Array(repeating: Tile(), count: 4), count: 4)
        score = 0
        addNewTile()
        addNewTile()
    }
    
    private func addNewTile() {
        var emptyTiles = [(Int, Int)]()
        for row in 0..<4 {
            for column in 0..<4 {
                if tiles[row][column].value == 0 {
                    emptyTiles.append((row, column))
                }
            }
        }
        if let randomTile = emptyTiles.randomElement() {
            tiles[randomTile.0][randomTile.1].value = [2, 4].randomElement()!
        }
    }
    
    private func checkGameOver() {
        if !tiles.flatMap({ $0 }).contains(where: { $0.value == 0 }) {
            var gameOver = true
            for row in 0..<4 {
                for column in 0..<4 {
                    if (row > 0 && tiles[row][column].value == tiles[row - 1][column].value) || 
                        (row < 3 && tiles[row][column].value == tiles[row + 1][column].value) || 
                        (column > 0 && tiles[row][column].value == tiles[row][column - 1].value) || 
                        (column < 3 && tiles[row][column].value == tiles[row][column + 1].value) {
                        gameOver = false
                    }
                }
            }
            if gameOver {
                // Handle game over
                print("Game Over!")
            }
        }
    }
}

struct Tile {
    var value: Int = 0
}

enum Direction {
    case up, down, left, right
}

