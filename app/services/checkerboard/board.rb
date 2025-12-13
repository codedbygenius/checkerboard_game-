module Checkerboard
  class Board
    BOARD_SIZE = 8

    attr_reader :squares

    def initialize
      @squares = Array.new(BOARD_SIZE) { Array.new(BOARD_SIZE) }
      initialize_squares
      initialize_pieces
    end

    def square_at(row, col)
      return nil if out_of_bounds?(row, col)
      @squares[row][col]
    end

    def pieces_for_color(color)
      pieces = []
      @squares.each do |row|
        row.each do |square|
          pieces << square.piece if square.piece && square.piece.color == color
        end
      end
      pieces
    end

    def to_hash
      {
        squares: @squares.map do |row|
          row.map do |square|
            {
              row: square.row,
              col: square.col,
              playable: square.playable?,
              piece: square.piece ? square.piece.to_hash : nil
            }
          end
        end
      }
    end

    def self.from_hash(data)
      board = allocate
      board.instance_variable_set(:@squares, Array.new(BOARD_SIZE) { Array.new(BOARD_SIZE) })

      data[:squares].each_with_index do |row_data, row_idx|
        row_data.each_with_index do |square_data, col_idx|
          square = Square.new(square_data[:row], square_data[:col])
          if square_data[:piece]
            square.piece = Piece.from_hash(square_data[:piece])
          end
          board.squares[row_idx][col_idx] = square
        end
      end

      board
    end

    private

    def initialize_squares
      BOARD_SIZE.times do |row|
        BOARD_SIZE.times do |col|
          @squares[row][col] = Square.new(row, col)
        end
      end
    end

    def initialize_pieces
      # Place red pieces (rows 0-2)
      3.times do |row|
        BOARD_SIZE.times do |col|
          square = @squares[row][col]
          square.piece = Piece.new(:red, row, col) if square.playable?
        end
      end

      # Place black pieces (rows 5-7)
      (5..7).each do |row|
        BOARD_SIZE.times do |col|
          square = @squares[row][col]
          square.piece = Piece.new(:black, row, col) if square.playable?
        end
      end
    end

    def out_of_bounds?(row, col)
      row < 0 || row >= BOARD_SIZE || col < 0 || col >= BOARD_SIZE
    end
  end
end
